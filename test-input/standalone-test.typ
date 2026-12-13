#import "../academic_pagella.typ": academic-pagella, hrule

#show: academic-pagella.with(
  title: [Standalone Academic Pagella Test],
  subtitle: [Pure Typst without Pandoc or LaTeX],
  authors: ("Jane Smith", "John Doe"),
  date: [December 13, 2026],
)

= Introduction

This standalone document uses `academic_pagella.typ` directly.#footnote[See the
#link("https://typst.app/docs/")[Typst documentation].] Inline math such as
$x in RR$ uses TeX Gyre Pagella Math. A long identifier such as
`very_long_module_name/sub_package/handler_function.rs` can wrap.

#hrule

== Lists and Quotes

- First arrow bullet
- Second arrow bullet with CJK characters (你好世界 / #text(lang: "ja")[こんにちは])
  - Nested bullet

#quote[Typography is the craft of endowing human language with a durable visual form.]

== Table

#table(
  columns: 3,
  table.header([Model], [Score], [Latency (ms)]),
  table.hline(),
  [Alpha], [91.4], [12.3],
  [Beta], [94.8], [18.7],
)
