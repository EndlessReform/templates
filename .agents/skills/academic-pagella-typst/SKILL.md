---
name: academic-pagella-typst
description: Create, edit, or compile native Typst documents with this repository's Academic Pagella template.
---

# Academic Pagella in Typst

Import `academic-pagella` and apply it as a document show rule. The template defaults to US Letter, Pagella body text, and left-aligned table cells. Pass `title`, `subtitle`, `authors`, and `date` as needed. Use strings for author names to populate PDF metadata.

```typst
#import "/academic_pagella.typ": academic-pagella
#show: academic-pagella.with(
  title: [Research Notes],
  authors: ("Jane Smith",),
)

= Introduction

Start the document here.
```

Compile from the repository root so the import resolves and Typst loads the bundled fonts.

```sh
typst compile --root . --font-path fonts document.typ document.pdf
```

- Tag Japanese passages with `#text(lang: "ja")[日本語]` to select bundled Noto Serif JP. For an entire Japanese document, place `#set text(lang: "ja")` before the template show rule.
- Import `hrule` from the same file for the template's divider. Standard Typst headings, tables, and footnotes pick up the template styling.
- Use `test-input/standalone-test.typ` as the working example. Compile it with the same root and font path to check template changes.
