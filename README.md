# Templates

A minimal set of Academic Pagella templates for native Typst and for converting Markdown to PDF.

## Native Typst

Import `academic-pagella` from [academic_pagella.typ](academic_pagella.typ). The
[standalone fixture](test-input/standalone-test.typ) shows the title options,
tables, and footnotes. Tag Japanese passages with `#text(lang: "ja")[日本語]`.

```bash
typst compile --root . --font-path fonts test-input/standalone-test.typ standalone-test.pdf
```

The repo-local [Academic Pagella Typst skill](.agents/skills/academic-pagella-typst/SKILL.md)
covers creating and compiling native Typst documents.

## Markdown to Typst

From the repository root, use the Pandoc template and the bundled Pagella fonts.

```bash
pandoc example.md --from gfm+bracketed_spans \
  --template=academic_pagella.pandoc.typ \
  --lua-filter=filters/typst_literal_markers.lua \
  --pdf-engine=typst --pdf-engine-opt=--font-path=fonts \
  -o example.pdf
```

The Lua filter preserves literal markers such as a leading `+` in a table cell.
The template pairs Pagella with bundled Noto Serif JP for Japanese text. Set
`lang: ja` in the YAML frontmatter for a Japanese document, or tag Japanese
passages with `[日本語]{lang=ja}` in a multilingual document. Set
`-V CJKmainfont="Font Name"` to supply your own CJK fallback.

## LaTeX

For use with Pandoc.

```bash
pandoc example.md --from gfm -o example.pdf --template=academic_pagella.latex --pdf-engine=xelatex
```

`academic_pagella.latex` now supports permissive Unicode/CJK input when used
with `xelatex`. The template keeps the Pagella look for Latin text and uses a
separate CJK font automatically for Chinese, Japanese, and Korean glyphs.

If your system does not have `Arial Unicode MS`, override the CJK font with a
locally installed alternative:

```bash
pandoc example.md \
  --from gfm \
  --template=academic_pagella.latex \
  --pdf-engine=xelatex \
  -V CJKmainfont="Noto Sans CJK SC" \
  -o example.pdf
```

`pdflatex` is still fine for mostly Latin documents, but it is not a good fit
for general Unicode/CJK input.

Deep Research `.docx` citations can be converted from inline `[n]` links
to real footnotes with:

```bash
pandoc input.docx \
  --lua-filter=filters/deep_research_citation_footnotes.lua \
  --template=academic_pagella.latex \
  --pdf-engine=xelatex \
  -o output.pdf
```

### LaTeX preview

![academic-pagella](docs/assets/academic_pagella_preview.png)

## Test documents

[test-input/](test-input/) holds the source fixtures. Generated PDFs are ignored
by Git. The local `test-output/typst/` directory holds rendered Typst checks and
the Mincho comparison from the port.
