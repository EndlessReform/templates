# Templates

A minimal set of Academic Pagella templates for native Typst and for converting Markdown to PDF.

## Quickstart & Prerequisites

The Typst workflow requires **Pandoc**, **Typst**, and **Python 3** (stdlib only). No LaTeX / TeX Live installation is needed, and the Pagella, Latin Modern Mono, Pagella Math, and Noto Serif JP fonts are bundled in [fonts/](fonts/).

### macOS

```bash
brew install pandoc typst
```

### Arch Linux

Use `pandoc-cli` rather than `pandoc` to avoid pulling in the full Haskell dependency tree:

```bash
sudo pacman -S pandoc-cli typst python
```

### Debian / Ubuntu (including low-storage VPS)

`pandoc` and `typst` both ship standalone static Linux binaries with no LaTeX dependencies (~200 MB total). Using upstream release binaries is recommended on Debian because `apt`'s `pandoc` is often behind Pandoc 3.x and `typst` may not be in stable repos:

```bash
sudo apt update && sudo apt install --no-install-recommends -y python3 curl ca-certificates tar xz-utils
mkdir -p ~/.local/bin

# Pandoc (check https://github.com/jgm/pandoc/releases for the latest version)
PANDOC_VER=3.6.4
curl -fsSL "https://github.com/jgm/pandoc/releases/download/${PANDOC_VER}/pandoc-${PANDOC_VER}-linux-amd64.tar.gz" \
  | tar -xz --strip-components=2 -C ~/.local/bin "pandoc-${PANDOC_VER}/bin/pandoc"

# Typst (check https://github.com/typst/typst/releases for the latest version)
TYPST_VER=0.13.1
curl -fsSL "https://github.com/typst/typst/releases/download/v${TYPST_VER}/typst-x86_64-unknown-linux-musl.tar.xz" \
  | tar -xJ --strip-components=1 -C ~/.local/bin "typst-x86_64-unknown-linux-musl/typst"
```

Ensure `~/.local/bin` is on your `PATH` (for example in `~/.profile` or `~/.bashrc`). If you prefer `apt` for Pandoc on a recent Debian/Ubuntu release, `sudo apt install --no-install-recommends pandoc` will not install TeX Live.

### Global skill & CLI

From the repository root, symlink the skill globally for agents and optionally expose `render.py` on `PATH`:

```bash
mkdir -p ~/.agents/skills ~/.local/bin
ln -s "$(pwd)/.agents/skills/academic-pagella-typst" ~/.agents/skills/academic-pagella-typst
ln -s "$(pwd)/.agents/skills/academic-pagella-typst/scripts/render.py" ~/.local/bin/academic-pagella
```

[render.py](.agents/skills/academic-pagella-typst/scripts/render.py) dereferences symlinks automatically, so it works from any working directory:

```bash
academic-pagella document.md
```

On Linux, Latin, math, monospace, and Japanese (`lang: ja` or `[日本語]{lang=ja}`) work out of the box via bundled fonts. For untagged Chinese/Korean text, install `fonts-noto-cjk` (Debian) or `noto-fonts-cjk` (Arch) and pass `-- -V CJKmainfont="Noto Serif CJK SC"`.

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

The repo-local [Academic Pagella Typst skill](.agents/skills/academic-pagella-typst/SKILL.md)
covers both workflows.

## Native Typst

Import `academic-pagella` from [academic_pagella.typ](academic_pagella.typ). The
[standalone fixture](test-input/standalone-test.typ) shows the title options,
tables, and footnotes. Tag Japanese passages with `#text(lang: "ja")[日本語]`.

```bash
typst compile --root . --font-path fonts test-input/standalone-test.typ standalone-test.pdf
```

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
