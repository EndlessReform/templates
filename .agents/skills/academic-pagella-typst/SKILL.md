---
name: academic-pagella-typst
description: Convert Markdown directly to Academic Pagella PDFs with Pandoc and Typst, or use the same design in a native Typst document.
---

# Academic Pagella

Use the bundled helper script `scripts/render.py` inside this skill's directory (the same directory as this `SKILL.md`). It dereferences symlinks automatically to locate the templates, Lua filter, and bundled fonts, so it works from any working directory—even when this skill is symlinked globally.

Requires `pandoc` and `typst` on `PATH` (for `--to-typst`, only `pandoc` is required).

## Markdown to PDF

```sh
python3 <skill-dir>/scripts/render.py document.md
```

- Output defaults to `document.pdf` next to the input file; pass `-o out.pdf` to choose another path.
- To emit editable standalone Typst instead of a PDF, pass `--to-typst` or `-o document.typ`.
- Pass extra Pandoc flags after `--` (for example, `-- -V CJKmainfont="Hiragino Mincho ProN" --toc`).
- Set `title`, `subtitle`, `author`, and `date` in YAML frontmatter as needed.
- Set `lang: ja` in frontmatter for a Japanese document, or write `[日本語]{lang=ja}` for a Japanese passage. Both select the bundled Noto Serif JP font.

## Native Typst

Import the template as the local Typst package `@local/academic-pagella:0.1.0`—`render.py` stages this package and the bundled fonts automatically, so the `.typ` file can live anywhere without `--root` conflicts:

```typst
#import "@local/academic-pagella:0.1.0": academic-pagella, hrule

#show: academic-pagella.with(
  title: [Research Notes],
  subtitle: [Optional Subtitle],
  authors: ("Jane Smith",),
  date: [December 13, 2026],
)

= Introduction

Body text here. Tag Japanese passages with `#text(lang: "ja")[日本語]`.
```

Compile to PDF with:

```sh
python3 <skill-dir>/scripts/render.py document.typ
```

Pass extra `typst compile` flags after `--` (for example, `-- --ppi 144`).

## Optional CLI on PATH

If you want a short command in both interactive and non-interactive shells, symlink the script onto `PATH` (avoid shell aliases, which are skipped in non-interactive shells):

```sh
ln -s /path/to/templates/.agents/skills/academic-pagella-typst/scripts/render.py ~/.local/bin/academic-pagella
```
