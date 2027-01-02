#!/usr/bin/env python3
"""Verify GitHub Actions workflows declare explicit permissions and avoid unsafe triggers."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
WORKFLOWS = ROOT / ".github" / "workflows"


def main() -> int:
    errors: list[str] = []
    files = sorted(WORKFLOWS.glob("*.yml")) + sorted(WORKFLOWS.glob("*.yaml"))
    if not files:
        errors.append("no workflow files found")
    for path in files:
        text = path.read_text(encoding="utf-8")
        name = path.name
        if "\npermissions:" not in "\n" + text:
            errors.append(f"{name}: missing top-level permissions block")
        if "pull_request_target" in text:
            errors.append(f"{name}: unsafe pull_request_target trigger")
        if "permissions: write-all" in text:
            errors.append(f"{name}: broad write-all permissions")
    if errors:
        print("check_workflow_permissions: FAIL", file=sys.stderr)
        for err in errors:
            print(f"  - {err}", file=sys.stderr)
        return 1
    print(f"check_workflow_permissions: PASS ({len(files)} workflows)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
