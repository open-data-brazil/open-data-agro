#!/usr/bin/env python3
"""Verify README.md reflects the current catalog count and verification commands."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
README = ROOT / "README.md"
CATALOG = ROOT / "configs" / "catalog"

STALE_PHRASES = (
    "Phase 0 Go platform scaffold",
    "47 catalog datasets",
)


def active_catalog_count() -> int:
    ids: set[str] = set()
    for path in CATALOG.rglob("*.yaml"):
        if "_deferred" in path.parts or path.name == "registry.yaml":
            continue
        text = path.read_text(encoding="utf-8")
        ids.update(re.findall(r"dataset_id:\s*([a-z0-9._-]+)", text))
    return len(ids)


def main() -> int:
    if not README.is_file():
        print(f"check_readme_status: missing {README}", file=sys.stderr)
        return 1

    count = active_catalog_count()
    text = README.read_text(encoding="utf-8")
    errors: list[str] = []

    for phrase in STALE_PHRASES:
        if phrase in text:
            errors.append(f"stale phrase still present: {phrase!r}")

    required = (
        f"{count} catalog datasets",
        "make ci-collection-full-mvp",
        "make ci-go",
        "make verify",
        "make source-health-bot",
        "docs/ROADMAP.md",
        "docs/SOURCE-HEALTH.md",
    )
    for phrase in required:
        if phrase not in text:
            errors.append(f"missing required phrase: {phrase!r}")

    if errors:
        print("check_readme_status: FAIL", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1

    print(f"check_readme_status: PASS ({count} active catalog datasets reflected)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
