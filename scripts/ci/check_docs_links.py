#!/usr/bin/env python3
"""Verify relative Markdown links in tracked repository documentation resolve to existing files."""

from __future__ import annotations

import re
import sys
from pathlib import Path
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parents[2]
LINK_RE = re.compile(r"!?\[[^\]]*\]\(([^)]+)\)")
FENCE_RE = re.compile(r"```.*?```|~~~.*?~~~", re.S)
LOCAL_ONLY_PREFIXES = (".local/", "agent-rules/", "agent-harness/", ".cursor/")


def markdown_files() -> list[Path]:
    files: list[Path] = []
    for pattern in ("*.md", "docs/**/*.md", ".github/**/*.md"):
        files.extend(sorted(ROOT.glob(pattern)))
    return [path for path in files if path.is_file()]


def main() -> int:
    errors: list[str] = []
    checked = 0
    for path in markdown_files():
        text = FENCE_RE.sub("", path.read_text(encoding="utf-8", errors="replace"))
        for match in LINK_RE.finditer(text):
            target = match.group(1).strip().split()[0].strip("<>")
            if not target or target.startswith(("http://", "https://", "#", "mailto:")):
                continue
            relative = unquote(target.split("#", 1)[0])
            if not relative:
                continue
            normalized = str((path.parent / relative).resolve().relative_to(ROOT)) if (path.parent / relative).resolve().is_relative_to(ROOT) else relative
            if any(part in normalized for part in LOCAL_ONLY_PREFIXES):
                continue
            checked += 1
            if not (path.parent / relative).resolve().exists():
                errors.append(f"{path.relative_to(ROOT)}: broken link {target!r}")
    if errors:
        print("check_docs_links: FAIL", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1
    print(f"check_docs_links: PASS ({checked} relative links checked)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
