// academic_pagella.typ — Idiomatic Typst template for TeX Gyre Pagella on US Letter.
//
// Usage (standalone Typst):
//   #import "academic_pagella.typ": academic-pagella, hrule
//   #show: academic-pagella.with(
//     title: [My Document Title],
//     subtitle: [Optional Subtitle],
//     authors: ([Jane Smith],),
//     date: [February 7, 2026],
//   )
//
// Compile with vendored fonts:
//   typst compile --font-path fonts document.typ

// The rule sits slightly below its layout origin, as in the LaTeX divider.
#let hrule = block(
  above: 16.874pt,
  below: 11.807pt,
  move(dy: 2.788pt, line(length: 100%, stroke: 0.1pt + luma(65%))),
)

#let default-mainfont = ("TeX Gyre Pagella", "Arial Unicode MS")

#let academic-pagella(
  title: none,
  subtitle: none,
  authors: (),
  date: none,
  mainfont: default-mainfont,
  sansfont: ("TeX Gyre Heros", "Arial Unicode MS"),
  monofont: ("Latin Modern Mono", "Arial Unicode MS"),
  mathfont: "TeX Gyre Pagella Math",
  fontsize: 10.95pt * 72 / 72.27,
  paper: "us-letter",
  margin: (left: 1.3in, right: 1.3in, top: 1.25in, bottom: 1.3in),
  body,
) = {
  // --- Document metadata ---
  let _author-strings = authors
    .map(a => if type(a) == dictionary { a.name } else { a })
    .filter(a => type(a) == str)
  set document(
    title: if title != none { title } else { "" },
    author: _author-strings,
  )

  // --- Page geometry & bottom-left page numbers ---
  set page(
    paper: paper,
    margin: margin,
    footer-descent: 2.7 * fontsize,
    footer: context align(
      left,
      text(font: mainfont, size: fontsize, top-edge: "baseline", counter(page).display()),
    ),
  )

  // LaTeX article uses 10.95 TeX pt body text, an 11 TeX pt top skip,
  // and a 13.6 TeX pt baseline skip scaled by setspace.
  let _body-top = fontsize * 11 / 10.95
  let _body-baseline = fontsize * 13.6 * 1.02 / 10.95
  let _paragraph-skip = fontsize * 0.82

  // --- Base typography ---
  set text(
    font: mainfont,
    size: fontsize,
    overhang: true,
    top-edge: _body-top,
    // Allow a final paragraph line to carry over, as in the LaTeX reference.
    costs: (widow: 0%),
  )

  // Match the default prose stack so explicit font choices still take precedence.
  show text.where(lang: "ja", font: default-mainfont.map(lower)): set text(
    font: (default-mainfont.first(), "Noto Serif JP", default-mainfont.last()),
  )

  // --- Paragraphs: justified, no indent, slightly tight leading ---
  set par(
    justify: true,
    first-line-indent: 0pt,
    leading: _body-baseline - _body-top,
    spacing: _body-baseline - _body-top + _paragraph-skip,
    // Approximate microtype’s character-level adjustment on justified lines.
    justification-limits: (tracking: (min: -0.01em, max: 0.01em)),
  )

  // --- Math ---
  show math.equation: set text(font: mathfont)

  // --- Headings ---
  // Use the LaTeX heading baselines and keep Typst's numbering and references.
  // Negative bottom insets reproduce the tighter transitions between stacked
  // headings. The corresponding below spacing preserves the gap before prose.
  set heading(numbering: none)
  show heading: set text(weight: "regular")
  show heading: set par(justify: false)
  show heading: set block(sticky: true)
  show heading.where(level: 1): set text(
    size: 17.215pt,
    top-edge: 15.649pt,
    tracking: -0.0065em,
  )
  show heading.where(level: 1): set par(leading: 6.707pt)
  show heading.where(level: 1): set block(above: 34.198pt, below: 23.505pt, inset: (bottom: -2.325pt))
  show heading.where(level: 2): set text(size: 12.951pt, style: "italic", top-edge: _body-top)
  show heading.where(level: 2): set par(leading: 4.284pt)
  show heading.where(level: 2): set block(above: 26.321pt, below: 20.202pt, inset: (bottom: -3.486pt))
  show heading.where(level: 3): set text(size: fontsize, style: "italic")
  show heading.where(level: 3): set block(above: 21.625pt, below: 15.08pt)

  // --- Block quotes ---
  set quote(block: true)
  show quote.where(block: true): it => block(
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
  show raw: set text(font: monofont)

  // Allow unhyphenated line breaks after "_", "/", ".", and "-" in inline code.
  show raw.where(block: false): it => {
    set text(size: 1.17em)
    show regex("[_/.\\-]"): m => m + sym.zws
    it
  }

  show raw.where(block: true): it => block(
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
  set list(
    marker: (move(dy: -0.09em, math.equation(math.arrow.r)), [–], [·]),
    indent: 0pt,
    body-indent: 0.48em,
    spacing: 0.542em,
  )
  set enum(
    indent: 1.5pt,
    body-indent: 0.5em,
    spacing: 0.542em,
  )
  show list: set block(above: 1.596em, below: 1.82em)
  show enum: set block(above: 1.596em, below: 1.82em)

  // --- Tables: 9pt text, breakable across pages, booktabs-style rules ---
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: table): set figure.caption(position: top)
  show table: it => block(
    breakable: true,
    stroke: (bottom: 0.75pt + black),
    {
      set text(size: 9pt, top-edge: "cap-height")
      set par(justify: false, leading: 0.45em)
      it
    },
  )
  show table.cell.where(align: auto): set align(left)
  set table(
    inset: (x: 3pt, y: 3.4pt),
    stroke: (_, y) => if y == 0 {
      (top: 0.75pt + black)
    } else {
      none
    },
  )
  set table.hline(stroke: 0.45pt + black)

  // --- Footnotes: no rule, 8.5pt, full-size left-aligned "3." labels ---
  set footnote.entry(
    separator: none,
    gap: 0.5em,
    clearance: 1.35em,
  )
  show footnote.entry: it => {
    let loc = it.note.location()
    let num = counter(footnote).display(it.note.numbering, at: loc)
    set text(size: 8.5pt, top-edge: "cap-height")
    set par(leading: 0.36em, justify: true, first-line-indent: 0pt)
    box(width: 1.8em, link(loc)[#num.])
    it.note.body
  }

  // --- Title block ---
  if title != none {
    v(48.43pt)
    align(center, block(below: 34.2pt, sticky: true, {
      set text(top-edge: "cap-height")
      set par(justify: false, leading: 6.707pt, spacing: 14.41pt)
      text(size: 17.215pt, top-edge: 15.649pt, title)
      if subtitle != none {
        v(0.4em)
        text(size: 12pt, style: "italic", subtitle)
      }
      if authors.len() > 0 {
        v(16.85pt)
        let names = authors.map(a => if type(a) == dictionary { a.name } else { a })
        text(size: 11.955pt, names.map(name => [#name]).join(h(1.5em)))
      }
      if date != none {
        v(11pt)
        text(size: 11.955pt, date)
      }
    }))
  }

  body
}
