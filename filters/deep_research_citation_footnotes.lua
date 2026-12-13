-- Convert Deep Research inline citation links like "[12]" into real footnotes.
-- Also removes the trailing "citations appendix" block that appears after a
-- horizontal rule in exported .docx files when it clearly matches the pattern.

local function stringify(inlines_or_block)
  return pandoc.utils.stringify(inlines_or_block)
end

local function is_bracket_citation_link(link)
  if link.t ~= "Link" then
    return false
  end
  local label = stringify(link.content)
  return label:match("^%[%d+%]$") ~= nil
end

local function make_url_note(url, title)
  local display = { pandoc.Str(url) }
  local link = pandoc.Link(display, url, title or "")
  -- Use Plain instead of Para so footnote marker and content stay on one line.
  return pandoc.Note({ pandoc.Plain({ link }) })
end

local function paragraph_looks_like_reference_entry(block)
  if block.t ~= "Para" then
    return false
  end

  local txt = stringify(block)
  local has_url = txt:match("https?://") ~= nil
  if not has_url then
    return false
  end

  -- Typical forms seen in DR exports:
  -- "[1] [3] https://..."
  -- "https://..."
  return txt:match("^%[%d+%]") ~= nil or txt:match("^https?://") ~= nil
end

local function find_reference_section_start(blocks)
  for i, block in ipairs(blocks) do
    if block.t == "HorizontalRule" then
      local para_count = 0
      local ref_like_count = 0
      local max_probe = math.min(#blocks, i + 8)

      for j = i + 1, max_probe do
        if blocks[j].t == "Para" then
          para_count = para_count + 1
          if paragraph_looks_like_reference_entry(blocks[j]) then
            ref_like_count = ref_like_count + 1
          end
        end
      end

      if para_count >= 2 and ref_like_count >= 2 then
        return i
      end
    end
  end

  return nil
end

local function convert_citation_links_in_block(block)
  local converted = block:walk({
    Link = function(link)
      if is_bracket_citation_link(link) then
        return make_url_note(link.target, link.title)
      end
      return nil
    end
  })

  local function strip_space_before_notes(inlines)
    local out = pandoc.List()
    for _, inline in ipairs(inlines) do
      if inline.t == "Note" and #out > 0 and out[#out].t == "Space" then
        out:remove(#out)
      end
      out:insert(inline)
    end
    return out
  end

  -- Remove any whitespace immediately before a footnote marker so output is:
  -- "...word.\footnote{...}" instead of "...word. \footnote{...}"
  converted = converted:walk({
    Para = function(para)
      para.content = strip_space_before_notes(para.content)
      return para
    end,
    Plain = function(plain)
      plain.content = strip_space_before_notes(plain.content)
      return plain
    end
  })

  -- Ensure top-level Para/Plain blocks are normalized (root blocks are not
  -- guaranteed to be visited by the walk callbacks above).
  if converted.t == "Para" then
    converted.content = strip_space_before_notes(converted.content)
  elseif converted.t == "Plain" then
    converted.content = strip_space_before_notes(converted.content)
  end

  return converted
end

function Pandoc(doc)
  local cutoff = find_reference_section_start(doc.blocks)
  local filtered_blocks = pandoc.List()
  local limit = cutoff and (cutoff - 1) or #doc.blocks

  for i = 1, limit do
    filtered_blocks:insert(convert_citation_links_in_block(doc.blocks[i]))
  end

  return pandoc.Pandoc(filtered_blocks, doc.meta)
end
