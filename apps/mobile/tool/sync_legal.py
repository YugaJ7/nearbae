"""Sync bundled legal markdown assets from web/legal/ to apps/mobile/assets/legal/.

Usage:
    python apps/mobile/tool/sync_legal.py
    python apps/mobile/tool/sync_legal.py --check
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

LEGAL_FILES = ("terms.md", "privacy.md")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Copy legal markdown files from web/legal/ to apps/mobile/assets/legal/.",
    )
    parser.add_argument(
        "--check",
        action="store_true",
        help="Exit with status 1 if any bundled copy differs or is missing, without writing.",
    )
    args = parser.parse_args(argv)

    repo_root = Path(__file__).resolve().parents[3]
    source_dir = repo_root / "web" / "legal"
    target_dir = repo_root / "apps" / "mobile" / "assets" / "legal"

    if args.check:
        out_of_sync: list[str] = []
        for name in LEGAL_FILES:
            src = source_dir / name
            dst = target_dir / name
            if not src.is_file():
                print(f"Missing source file: {src}", file=sys.stderr)
                return 1
            if not dst.is_file() or src.read_bytes() != dst.read_bytes():
                out_of_sync.append(name)
        if out_of_sync:
            print(
                f"Out of sync: {', '.join(out_of_sync)}. "
                "Run python apps/mobile/tool/sync_legal.py",
                file=sys.stderr,
            )
            return 1
        print("Legal assets are in sync.")
        return 0

    target_dir.mkdir(parents=True, exist_ok=True)
    for name in LEGAL_FILES:
        src = source_dir / name
        dst = target_dir / name
        if not src.is_file():
            print(f"Missing source file: {src}", file=sys.stderr)
            return 1
        dst.write_bytes(src.read_bytes())
        print(f"Copied {src.relative_to(repo_root)} -> {dst.relative_to(repo_root)}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
