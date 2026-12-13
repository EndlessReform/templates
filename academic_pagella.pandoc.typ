// academic_pagella.pandoc.typ — self-contained Pandoc Typst template for Pagella on US Letter.
//
// Usage:
//   pandoc input.md --from gfm+bracketed_spans \
//     --template=academic_pagella.pandoc.typ \
//     --lua-filter=filters/typst_literal_markers.lua \
//     --pdf-engine=typst \
//     --pdf-engine-opt=--font-path=fonts \
//     -o output.pdf

// The rule sits slightly below its layout origin, as in the LaTeX divider.
#let horizontalRule = block(
  above: 16.874pt,
  below: 11.807pt,
  move(dy: 2.788pt, line(length: 100%, stroke: 0.1pt + luma(65%))),
)
#let divider() = horizontalRule

#set terms(hanging-indent: 1.5em)

#show figure.where(kind: table): set block(breakable: true)
#show figure.where(kind: table): set figure.caption(position: $if(table-caption-position)$$table-caption-position$$else$top$endif$)
#show figure.where(kind: image): set figure.caption(position: $if(figure-caption-position)$$figure-caption-position$$else$bottom$endif$)

$if(highlighting-definitions)$
// Syntax highlighting definitions from Pandoc skylighting:
$highlighting-definitions$
$endif$

$if(csl-settings)$
#show <refs>: set par(
$if(csl-hanging-indent)$
  hanging-indent: $csl-hanging-indent$,
$else$
  hanging-indent: 1.5em,
$endif$
$if(csl-entry-spacing)$
  spacing: $csl-entry-spacing$,
$endif$
)
$endif$

$if(smart)$
$else$
#set smartquote(enabled: false)
$endif$

// --- Font stack ---
#let _mainfont = (
$if(mainfont)$
  "$mainfont$",
$else$
  "TeX Gyre Pagella",
$endif$
$if(CJKmainfont)$
  "$CJKmainfont$",
$else$
  "Arial Unicode MS",
$endif$
)

#let _monofont = (
$if(monofont)$
  "$monofont$",
$else$
  "Latin Modern Mono",
$endif$
$if(CJKmainfont)$
  "$CJKmainfont$",
$else$
  "Arial Unicode MS",
$endif$
)

#let _mathfont = $if(mathfont)$"$mathfont$"$else$"TeX Gyre Pagella Math"$endif$
#let _fontsize = $if(fontsize)$$fontsize$$else$(10.95pt * 72 / 72.27)$endif$

// LaTeX article uses 10.95 TeX pt body text, an 11 TeX pt top skip,
// and a 13.6 TeX pt baseline skip scaled by setspace.
#let _body-top = _fontsize * 11 / 10.95
#let _body-baseline = _fontsize * 13.6 * 1.02 / 10.95
#let _paragraph-skip = _fontsize * 0.82

// --- Document metadata ---
#set document(
$if(title)$
  title: [$title$],
$endif$
$if(author)$
  author: ($for(author)$"$if(author.name)$$author.name/nowrap$$else$$author/nowrap$$endif$",$endfor$),
$endif$
)

// --- Page geometry & bottom-left page numbers ---
#set page(
  paper: $if(papersize)$"$papersize$"$else$"us-letter"$endif$,
  margin: (
    left: $if(margin-left)$$margin-left$$else$1.3in$endif$,
    right: $if(margin-right)$$margin-right$$else$1.3in$endif$,
    top: $if(margin-top)$$margin-top$$else$1.25in$endif$,
    bottom: $if(margin-bottom)$$margin-bottom$$else$1.3in$endif$,
  ),
  footer-descent: 2.7 * _fontsize,
  footer: context align(
    left,
    text(font: _mainfont, size: _fontsize, top-edge: "baseline", counter(page).display()),
  ),
)

// --- Base typography ---
#set text(
  font: _mainfont,
  size: _fontsize,
  overhang: true,
  top-edge: _body-top,
  // Allow a final paragraph line to carry over, as in the LaTeX reference.
  costs: (widow: 0%),
$if(lang)$
  lang: "$lang$",
$endif$
$if(region)$
  region: "$region$",
$endif$
)

// Keep the Japanese serif fallback local to Japanese prose.
$if(CJKmainfont)$
$else$
#show text.where(lang: "ja", font: _mainfont.map(lower)): set text(
  font: (_mainfont.first(), "Noto Serif JP", _mainfont.last()),
)
$endif$

// --- Paragraphs: justified, no indent, slightly tight leading ---
#set par(
  justify: true,
  first-line-indent: 0pt,
  leading: _body-baseline - _body-top,
  spacing: _body-baseline - _body-top + _paragraph-skip,
  // Approximate microtype’s character-level adjustment on justified lines.
  justification-limits: (tracking: (min: -0.01em, max: 0.01em)),
)

// --- Math ---
#show math.equation: set text(font: _mathfont)

// --- Headings ---
// Use the LaTeX heading baselines and keep Typst's numbering and references.
// Negative bottom insets reproduce the tighter transitions between stacked
// headings. The corresponding below spacing preserves the gap before prose.
#set heading(numbering: $if(section-numbering)$"$section-numbering$"$else$none$endif$)
#show heading: set text(weight: "regular")
#show heading: set par(justify: false)
#show heading: set block(sticky: true)
#show heading.where(level: 1): set text(
  size: 17.215pt,
  top-edge: 15.649pt,
  tracking: -0.0065em,
)
#show heading.where(level: 1): set par(leading: 6.707pt)
#show heading.where(level: 1): set block(above: 34.198pt, below: 23.505pt, inset: (bottom: -2.325pt))
#show heading.where(level: 2): set text(size: 12.951pt, style: "italic", top-edge: _body-top)
#show heading.where(level: 2): set par(leading: 4.284pt)
#show heading.where(level: 2): set block(above: 26.321pt, below: 20.202pt, inset: (bottom: -3.486pt))
#show heading.where(level: 3): set text(size: _fontsize, style: "italic")
#show heading.where(level: 3): set block(above: 21.625pt, below: 15.08pt)

// --- Block quotes ---
#set quote(block: true)
#show quote.where(block: true): it => block(
  above: 15.635pt,
  below: 17.261pt,
  inset: (left: 1.5em, right: 0pt),
  text(size: 9.963pt, top-edge: _body-top, {
    set par(leading: 1.235pt, spacing: 10.18pt)
    it.body
    if it.attribution != none {
      parbreak()
      align(right, [— #it.attribution])
    }
  }),
)

// --- Code (inline & block) ---
#show raw: set text(font: _monofont)

// Allow unhyphenated line breaks after "_", "/", ".", and "-" in inline code.
#show raw.where(block: false): it => {
  set text(size: 1.17em)
  show regex("[_/.\\-]"): m => m + sym.zws
  it
}

#show raw.where(block: true): it => block(
  above: 1.7em,
  below: 1.7em,
  inset: (left: 1.2em, top: 0.15em, bottom: 0.15em),
  width: 100%,
  {
    set par(leading: 0.565em)
    text(size: 10.5pt, top-edge: "cap-height", it)
  },
)

// --- Lists ---
// The arrow is a math glyph in the LaTeX template.
#set list(
  marker: (move(dy: -0.09em, math.equation(math.arrow.r)), [–], [·]),
  indent: 0pt,
  body-indent: 0.48em,
  spacing: 0.542em,
)
#set enum(
  indent: 1.5pt,
  body-indent: 0.5em,
  spacing: 0.542em,
)
#show list: set block(above: 1.596em, below: 1.82em)
#show enum: set block(above: 1.596em, below: 1.82em)

// --- Tables: 9pt text, breakable across pages, booktabs-style rules ---
#show table: it => block(
  breakable: true,
  stroke: (bottom: 0.75pt + black),
  {
    set text(size: 9pt, top-edge: "cap-height")
    set par(justify: false, leading: 0.45em)
    it
  },
)
// Pandoc centers the table as a whole. Default cells align independently.
#show table.cell.where(align: auto): set align(left)
#set table(
  inset: (x: 3pt, y: 3.4pt),
  stroke: (_, y) => if y == 0 {
    (top: 0.75pt + black)
  } else {
    none
  },
)
#set table.hline(stroke: 0.45pt + black)

// --- Footnotes: no rule, 8.5pt, full-size left-aligned "3." labels ---
#set footnote.entry(
  separator: none,
  gap: 0.5em,
  clearance: 1.35em,
)
#show footnote.entry: it => {
  let loc = it.note.location()
  let num = counter(footnote).display(it.note.numbering, at: loc)
  set text(size: 8.5pt, top-edge: "cap-height")
  set par(leading: 0.36em, justify: true, first-line-indent: 0pt)
  box(width: 1.8em, link(loc)[#num.])
  it.note.body
}

$for(header-includes)$
$header-includes$
$endfor$

// --- Title block ---
$if(title)$
#v(48.43pt)
#align(center, block(below: 34.2pt, sticky: true, {
  set text(top-edge: "cap-height")
  set par(justify: false, leading: 6.707pt, spacing: 14.41pt)
  text(size: 17.215pt, top-edge: 15.649pt, [$title$])
$if(subtitle)$
  v(0.4em)
  text(size: 12pt, style: "italic", [$subtitle$])
$endif$
$if(author)$
  v(16.85pt)
  text(size: 11.955pt, ($for(author)$[$if(author.name)$$author.name$$else$$author$$endif$],$endfor$).join(h(1.5em)))
$endif$
$if(date)$
  v(11pt)
  text(size: 11.955pt, [$date$])
$endif$
}))
$endif$

$for(include-before)$
$include-before$
$endfor$

$if(toc)$
#outline(
  title: auto,
  depth: $if(toc-depth)$$toc-depth$$else$3$endif$,
)
$endif$

$body$

$if(citations)$
$for(nocite-ids)$
#cite(label("${it}"), form: none)
$endfor$
$if(csl)$
#set bibliography(style: "$csl$")
$elseif(bibliographystyle)$
#set bibliography(style: "$bibliographystyle$")
$endif$
$if(bibliography)$
#bibliography(($for(bibliography)$"$bibliography$"$sep$,$endfor$)$if(full-bibliography)$, full: true$endif$)
$endif$
$endif$

$for(include-after)$
$include-after$
$endfor$
