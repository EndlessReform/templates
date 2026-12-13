#!/usr/bin/env python3
"""Render Markdown or native Typst documents with the Academic Pagella template.

Designed to live inside `.agents/skills/academic-pagella-typst/scripts/` and work
even when the skill directory (or this script itself) is symlinked globally and
invoked from any working directory.
"""

from __future__ import annotations

import argparse
import os
import shlex
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

REQUIRED_ASSETS = (
    "academic_pagella.pandoc.typ",
    "academic_pagella.typ",
    "filters/typst_literal_markers.lua",
    "fonts",
)

MARKDOWN_EXTS = {".md", ".markdown", ".mdown", ".mkd"}
TYPST_EXTS = {".typ"}

TYPST_PACKAGE_NAME = "academic-pagella"
TYPST_PACKAGE_VERSION = "0.1.0"


class RenderError(Exception):
    """User- and agent-facing error with actionable guidance."""


def find_repo_root() -> Path:
    """Locate the templates repository root, dereferencing any symlinks."""
    env_root = os.environ.get("ACADEMIC_PAGELLA_ROOT")
    if env_root:
        candidate = Path(env_root).expanduser().resolve()
        missing = [a for a in REQUIRED_ASSETS if not (candidate / a).exists()]
        if not missing:
            return candidate
        raise RenderError(
            f"ACADEMIC_PAGELLA_ROOT={env_root!r} (resolved to {candidate}) is missing "
            f"required template assets: {', '.join(missing)}."
        )

    script_path = Path(__file__).resolve()
    searched: list[Path] = []
    for parent in script_path.parents:
        searched.append(parent)
        if all((parent / asset).exists() for asset in REQUIRED_ASSETS):
            return parent

    searched_list = "\n  - ".join(str(p) for p in searched[:6])
    raise RenderError(
        "Could not locate the Academic Pagella templates repository.\n"
        f"Resolved script path: {script_path}\n"
        f"Expected to find: {', '.join(REQUIRED_ASSETS)}\n"
        f"Searched ancestors:\n  - {searched_list}\n"
        "Fix: keep this script symlinked to the templates repository, or set "
        "ACADEMIC_PAGELLA_ROOT=/path/to/templates."
    )


def require_binary(name: str, *, purpose: str, hint: str | None = None) -> str:
    """Return path to `name` on PATH, or raise a literate error if missing."""
    path = shutil.which(name)
    if path:
        return path

    install_hints = {
        "pandoc": "Install on macOS with `brew install pandoc` (or see https://pandoc.org/installing.html).",
        "typst": "Install on macOS with `brew install typst` (or see https://typst.app/open-source/#download).",
    }
    lines = [
        f"Required tool `{name}` was not found on PATH.",
        f"Why it is needed: {purpose}",
    ]
    if name in install_hints:
        lines.append(install_hints[name])
    if hint:
        lines.append(hint)
    lines.append(f"Current PATH: {os.environ.get('PATH', '(unset)')}")
    raise RenderError("\n".join(lines))


def detect_mode(input_path: Path, explicit_mode: str | None) -> str:
    if explicit_mode:
        return explicit_mode
    suffix = input_path.suffix.lower()
    if suffix in MARKDOWN_EXTS:
        return "markdown"
    if suffix in TYPST_EXTS:
        return "typst"
    raise RenderError(
        f"Cannot infer input mode from file extension {suffix!r} ({input_path}).\n"
        f"Supported extensions: {', '.join(sorted(MARKDOWN_EXTS))} (Markdown) "
        f"or {', '.join(sorted(TYPST_EXTS))} (native Typst).\n"
        "Pass `--mode markdown` or `--mode typst` to override."
    )


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="render.py",
        description=(
            "Render a Markdown (.md) or native Typst (.typ) document with the "
            "Academic Pagella template and bundled fonts."
        ),
        epilog=(
            "Pass extra flags to pandoc or typst after `--`, e.g.:\n"
            "  render.py notes.md -- -V CJKmainfont='Hiragino Mincho ProN' --toc\n"
            "  render.py paper.typ -o paper.pdf -- --ppi 144"
        ),
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    parser.add_argument(
        "input",
        type=Path,
        help="Path to the input Markdown (.md) or Typst (.typ) file.",
    )
    parser.add_argument(
        "-o",
        "--output",
        type=Path,
        default=None,
        help=(
            "Output file path. Defaults to `<input>.pdf` next to the input file "
            "(or `<input>.typ` when `--to-typst` is set)."
        ),
    )
    parser.add_argument(
        "--to-typst",
        action="store_true",
        help="For Markdown input, emit standalone editable `.typ` instead of PDF.",
    )
    parser.add_argument(
        "--mode",
        choices=("markdown", "typst"),
        default=None,
        help="Override input type detection (`markdown` or `typst`).",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Print resolved template paths and the exact command without running it.",
    )
    return parser


def run_command(cmd: list[str], *, tool_name: str) -> None:
    try:
        subprocess.run(cmd, check=True)
    except FileNotFoundError as exc:
        raise RenderError(
            f"Failed to launch `{tool_name}`: executable not found ({exc})."
        ) from exc
    except subprocess.CalledProcessError as exc:
        quoted = shlex.join(cmd)
        raise RenderError(
            f"`{tool_name}` exited with status {exc.returncode}.\n"
            f"Command:\n  {quoted}"
        ) from exc


def render_markdown(
    *,
    repo_root: Path,
    input_path: Path,
    output_path: Path,
    to_typst: bool,
    extra_args: list[str],
    dry_run: bool,
) -> None:
    pandoc = require_binary(
        "pandoc",
        purpose="converting Markdown to Academic Pagella Typst/PDF.",
    )
    if not to_typst:
        require_binary(
            "typst",
            purpose="compiling the Pandoc-generated Typst document into a PDF.",
            hint="Tip: pass `--to-typst` if you only want editable `.typ` output without `typst` installed.",
        )

    template = repo_root / "academic_pagella.pandoc.typ"
    lua_filter = repo_root / "filters" / "typst_literal_markers.lua"
    fonts_dir = repo_root / "fonts"

    cmd = [
        pandoc,
        str(input_path),
        "--from",
        "gfm+bracketed_spans",
        f"--template={template}",
        f"--lua-filter={lua_filter}",
    ]
    if to_typst:
        cmd.extend(["--to", "typst", "--standalone"])
    else:
        cmd.extend(
            [
                "--pdf-engine=typst",
                f"--pdf-engine-opt=--font-path={fonts_dir}",
            ]
        )

    cmd.extend(extra_args)
    cmd.extend(["-o", str(output_path)])

    if dry_run:
        print(f"Repo root: {repo_root}")
        print(f"Command:   {shlex.join(cmd)}")
        return

    output_path.parent.mkdir(parents=True, exist_ok=True)
    run_command(cmd, tool_name="pandoc")
    print(f"Wrote {output_path}")


def stage_local_typst_package(repo_root: Path, staging_root: Path) -> None:
    """Create `@local/academic-pagella:0.1.0` in a temporary package directory."""
    pkg_dir = staging_root / "local" / TYPST_PACKAGE_NAME / TYPST_PACKAGE_VERSION
    pkg_dir.mkdir(parents=True, exist_ok=True)
    (pkg_dir / "typst.toml").write_text(
        (
            "[package]\n"
            f'name = "{TYPST_PACKAGE_NAME}"\n'
            f'version = "{TYPST_PACKAGE_VERSION}"\n'
            'entrypoint = "lib.typ"\n'
        ),
        encoding="utf-8",
    )
    shutil.copy2(repo_root / "academic_pagella.typ", pkg_dir / "lib.typ")


def render_typst(
    *,
    repo_root: Path,
    input_path: Path,
    output_path: Path,
    extra_args: list[str],
    dry_run: bool,
) -> None:
    typst = require_binary(
        "typst",
        purpose="compiling native Typst (`.typ`) documents to PDF.",
    )
    fonts_dir = repo_root / "fonts"

    has_custom_root = any(
        arg == "--root" or arg.startswith("--root=") for arg in extra_args
    )

    if dry_run:
        cmd = [
            typst,
            "compile",
            f"--font-path={fonts_dir}",
            "--package-path=<temp-package-dir>",
        ]
        if not has_custom_root:
            cmd.append(f"--root={input_path.parent}")
        cmd.extend(extra_args)
        cmd.extend([str(input_path), str(output_path)])
        print(f"Repo root: {repo_root}")
        print(f"Package:   @local/{TYPST_PACKAGE_NAME}:{TYPST_PACKAGE_VERSION}")
        print(f"Command:   {shlex.join(cmd)}")
        return

    output_path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="academic-pagella-pkg-") as tmpdir:
        pkg_root = Path(tmpdir)
        stage_local_typst_package(repo_root, pkg_root)
        cmd = [
            typst,
            "compile",
            f"--font-path={fonts_dir}",
            f"--package-path={pkg_root}",
        ]
        if not has_custom_root:
            cmd.append(f"--root={input_path.parent}")
        cmd.extend(extra_args)
        cmd.extend([str(input_path), str(output_path)])
        run_command(cmd, tool_name="typst")

    print(f"Wrote {output_path}")


def main(argv: list[str] | None = None) -> int:
    raw_argv = list(sys.argv[1:] if argv is None else argv)
    if "--" in raw_argv:
        sep = raw_argv.index("--")
        script_args = raw_argv[:sep]
        extra_args = raw_argv[sep + 1 :]
    else:
        script_args = raw_argv
        extra_args = []

    parser = build_parser()
    args = parser.parse_args(script_args)

    try:
        repo_root = find_repo_root()
        input_path = args.input.expanduser().resolve()
        if not input_path.exists():
            raise RenderError(f"Input file does not exist: {input_path}")
        if not input_path.is_file():
            raise RenderError(f"Input path is not a regular file: {input_path}")

        mode = detect_mode(input_path, args.mode)

        if mode == "typst" and args.to_typst:
            raise RenderError(
                "`--to-typst` only applies to Markdown inputs; "
                f"{input_path.name} is already a Typst file."
            )

        to_typst = args.to_typst
        if args.output is not None:
            output_path = args.output.expanduser().resolve()
            if mode == "markdown" and output_path.suffix.lower() == ".typ":
                to_typst = True
        else:
            default_ext = ".typ" if to_typst else ".pdf"
            output_path = input_path.with_suffix(default_ext)

        if mode == "markdown":
            render_markdown(
                repo_root=repo_root,
                input_path=input_path,
                output_path=output_path,
                to_typst=to_typst,
                extra_args=extra_args,
                dry_run=args.dry_run,
            )
        else:
            render_typst(
                repo_root=repo_root,
                input_path=input_path,
                output_path=output_path,
                extra_args=extra_args,
                dry_run=args.dry_run,
            )
        return 0
    except RenderError as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
