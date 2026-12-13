-- Preserve literal markers at the start of Pandoc inline content. The Typst
-- writer can emit them unescaped inside [content], where they become markup.
local function escape_markers(inlines)
  local changed = false
  local line_start = true
  for i, inline in ipairs(inlines) do
    local next_inline = inlines[i + 1]
    if line_start and inline.t == "Str" and next_inline and next_inline.t == "Space" then
      local token = inline.text
      if token == "+" or token == "-" or token == "/" or token:match("^=+$")
          or token:match("^%d+%.$") then
        inlines[i] = pandoc.RawInline("typst", "\\" .. token)
        changed = true
      end
    end
    line_start = inline.t == "SoftBreak" or inline.t == "LineBreak"
  end
  if changed then return inlines end
end

if FORMAT == "typst" then
  return { { Inlines = escape_markers } }
end
