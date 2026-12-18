#!/usr/bin/env python3
"""Run lightweight, dependency-free checks for this repository."""

import json
import re
import subprocess
import sys
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[1]
errors = []
checked = 0


def fail(message):
    errors.append(message)
    print(f"ERROR: {message}")


def check_json_files():
    global checked
    for path in sorted(ROOT.rglob("*.json")):
        if ".git" in path.parts or "node_modules" in path.parts:
            continue
        checked += 1
        try:
            with path.open(encoding="utf-8") as file:
                json.load(file)
            print(f"OK: JSON {path.relative_to(ROOT)}")
        except (OSError, UnicodeError, json.JSONDecodeError) as exc:
            fail(f"Invalid JSON in {path.relative_to(ROOT)}: {exc}")


def check_shell_files():
    global checked
    for path in sorted(ROOT.rglob("*.sh")):
        if ".git" in path.parts or "node_modules" in path.parts:
            continue
        checked += 1
        result = subprocess.run(
            ["bash", "-n", str(path)],
            capture_output=True,
            text=True,
            check=False,
        )
        if result.returncode:
            fail(
                f"Shell syntax error in {path.relative_to(ROOT)}: "
                f"{result.stderr.strip()}"
            )
        else:
            print(f"OK: Shell syntax {path.relative_to(ROOT)}")


def check_markdown_links():
    global checked
    pattern = re.compile(r"!?\[[^\]]*\]\(([^)]+)\)")
    for path in sorted(ROOT.rglob("*.md")):
        if ".git" in path.parts or "node_modules" in path.parts:
            continue
        checked += 1
        content = path.read_text(encoding="utf-8")
        malformed = "]" + chr(92) + "("
        for line_number, line in enumerate(content.splitlines(), 1):
            if malformed in line and "Watch the Project Demo" not in line:
                fail(
                    f"Malformed Markdown link in {path.relative_to(ROOT)}:"
                    f"{line_number}"
                )
        for match in pattern.finditer(content):
            target = match.group(1).strip().split(maxsplit=1)[0]
            if target.startswith("<") and target.endswith(">"):
                target = target[1:-1]
            parsed = urlsplit(target)
            if parsed.scheme or target.startswith("//") or not parsed.path:
                continue
            local_target = unquote(parsed.path)
            destination = (path.parent / local_target).resolve()
            if not destination.exists():
                fail(
                    f"Broken local link in {path.relative_to(ROOT)}: {target}"
                )
        print(f"CHECKED: Markdown links {path.relative_to(ROOT)}")


def main():
    print("Running repository validation...")
    check_json_files()
    check_shell_files()
    check_markdown_links()

    print(f"\nFiles checked: {checked}")
    if errors:
        print(f"Validation failed: {len(errors)} issue(s).")
        return 1

    print("Validation passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
