-- table_widths.lua — give wide tables wrapping column widths.
--
-- Pandoc's gfm reader (and markdown pipe tables whose separator row is short)
-- leaves every column at ColWidthDefault. The LaTeX writer then emits `l`
-- columns that never wrap, so tables with long cells run off the page.
--
-- For any table whose columns are all ColWidthDefault and whose widest row is
-- longer than WRAP_AT characters, assign widths like a browser's auto table
-- layout: each column gets at least its longest word, and leftover space goes
-- to the columns with the most text. Short columns stay at natural width.
-- Tables that already carry widths, or are narrow enough to fit, are untouched.
--
-- Usage: pandoc in.md --from gfm --lua-filter=filters/table_widths.lua ...

local WRAP_AT = 72      -- same threshold pandoc's markdown reader uses
local MIN_SHARE = 0.25  -- floor: a column gets at least 25%/ncols of the width
local TEXT_WIDTH_PT = 425 -- letterpaper minus the template's 1.3in margins
local CHAR_PT = 4.4       -- average glyph advance of 9pt Pagella
local stringify = pandoc.utils.stringify
local function ulen(s) return utf8.len(s) or #s end -- characters, not bytes

local function rows_of(tbl)
  local rows = {}
  for _, r in ipairs(tbl.head.rows) do rows[#rows + 1] = r end
  for _, body in ipairs(tbl.bodies) do
    for _, r in ipairs(body.head) do rows[#rows + 1] = r end
    for _, r in ipairs(body.body) do rows[#rows + 1] = r end
  end
  for _, r in ipairs(tbl.foot.rows) do rows[#rows + 1] = r end
  return rows
end

function Table(tbl)
  local ncols = #tbl.colspecs
  if ncols < 2 then return nil end
  for _, spec in ipairs(tbl.colspecs) do
    local w = spec[2]
    if w ~= nil and w ~= pandoc.ColWidthDefault and type(w) == "number" and w > 0 then
      return nil -- widths already set by the author/reader
    end
  end

  -- Measure each column: natural width (longest cell) and minimum width
  -- (longest single word, so nothing is broken mid-word), in characters.
  local natural, minimum = {}, {}
  for i = 1, ncols do natural[i], minimum[i] = 1, 1 end
  local widest_row = 0
  for _, row in ipairs(rows_of(tbl)) do
    local rowlen, col = 0, 1
    for _, cell in ipairs(row.cells) do
      local text = stringify(cell.contents)
      local len = ulen(text)
      rowlen = rowlen + len
      local span = cell.col_span or 1
      if span == 1 and col <= ncols then
        if len > natural[col] then natural[col] = len end
        for word in text:gmatch("%S+") do
          if ulen(word) > minimum[col] then minimum[col] = ulen(word) end
        end
      end
      col = col + span
    end
    if rowlen > widest_row then widest_row = rowlen end
  end
  if widest_row + 3 * (ncols - 1) <= WRAP_AT then return nil end

  -- Available characters per line at the template's 9pt table font:
  -- ~425pt text width, ~4.4pt per character, 12pt padding per column.
  local avail = (TEXT_WIDTH_PT - 12 * ncols) / CHAR_PT
  for i = 1, ncols do
    minimum[i] = math.min(minimum[i] + 1, natural[i] + 1)
    natural[i] = natural[i] + 1
  end

  -- Auto table layout: everyone gets their minimum, then the remaining
  -- space is shared in proportion to how much more each column wants.
  local widths, summin, sumextra = {}, 0, 0
  for i = 1, ncols do
    summin = summin + minimum[i]
    sumextra = sumextra + (natural[i] - minimum[i])
  end
  local spare = avail - summin
  for i = 1, ncols do
    if spare <= 0 or sumextra == 0 then
      widths[i] = minimum[i]
    else
      local want = natural[i] - minimum[i]
      widths[i] = minimum[i] + math.min(want, spare * want / sumextra)
    end
  end

  local total = 0
  for i = 1, ncols do total = total + widths[i] end
  local scale = math.min(1, avail / total) -- never wider than the page
  for i = 1, ncols do
    local share = widths[i] * scale / avail
    tbl.colspecs[i] = { tbl.colspecs[i][1], math.max(share, MIN_SHARE / ncols) }
  end
  return tbl
end
