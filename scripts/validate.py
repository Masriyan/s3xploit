#!/usr/bin/env python3
"""S3xPloit validator — deterministic, no model calls, no network.

Checks every skill against the repo contract and fails CI on violations.

    python3 scripts/validate.py                 # full run
    python3 scripts/validate.py --installed DIR # validate an installed copy
    python3 scripts/validate.py --write-index   # regenerate skills.json first

Exit 0 clean, 1 with a file:line list of failures.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILLS = ROOT / "skills"
NAME_RE = re.compile(r"^s3x-[a-z0-9]+(-[a-z0-9]+)*$")
REQUIRED_SECTIONS = [
    "when to use",
    "preconditions",
    "telemetry map",
    "failure modes",
    "checklist",
    "handoff",
]
MAX_DESC = 1024
MIN_LINES, MAX_LINES = 60, 700

SECRET_PATTERNS = [
    (re.compile(r"AKIA[0-9A-Z]{16}"), "AWS access key"),
    (re.compile(r"ghp_[A-Za-z0-9]{36}"), "GitHub token"),
    (re.compile(r"xox[baprs]-[A-Za-z0-9-]{10,}"), "Slack token"),
    (re.compile(r"-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----"), "private key"),
    (re.compile(r"sk_live_[A-Za-z0-9]{20,}"), "Stripe live key"),
]

errors: list[str] = []
warnings: list[str] = []


def fail(path: Path, line: int, msg: str) -> None:
    errors.append(f"{path.relative_to(ROOT)}:{line}: {msg}")


def parse_frontmatter(path: Path, text: str) -> tuple[dict, int]:
    if not text.startswith("---\n"):
        fail(path, 1, "missing frontmatter (must start with '---' on line 1)")
        return {}, 0
    end = text.find("\n---", 4)
    if end < 0:
        fail(path, 1, "unterminated frontmatter")
        return {}, 0
    block = text[4:end]
    meta: dict[str, object] = {}
    list_key = None
    for raw in block.splitlines():
        if not raw.strip():
            continue
        if raw.startswith("  - ") and list_key:
            meta.setdefault(list_key, []).append(raw.strip()[2:])
            continue
        if ":" not in raw:
            fail(path, 1, f"unparseable frontmatter line: {raw!r}")
            continue
        key, _, val = raw.partition(":")
        key, val = key.strip(), val.strip()
        if val.startswith("[") and val.endswith("]"):
            meta[key] = [v.strip().strip("'\"") for v in val[1:-1].split(",") if v.strip()]
            list_key = None
        elif val:
            meta[key] = val.strip("'\"")
            list_key = None
        else:
            list_key = key
            meta[key] = []
    return meta, text[:end].count("\n") + 2


def check_skill(path: Path) -> dict | None:
    text = path.read_text(encoding="utf-8")
    lines = text.splitlines()
    meta, body_start = parse_frontmatter(path, text)
    folder = path.parent.name

    if not meta:
        return None
    name = str(meta.get("name", ""))
    desc = str(meta.get("description", ""))

    if not name:
        fail(path, 1, "frontmatter missing 'name'")
    elif name != folder:
        fail(path, 1, f"name '{name}' != folder '{folder}'")
    elif not NAME_RE.match(name):
        fail(path, 1, f"name '{name}' is not kebab-case s3x-<domain>-<job>")
    if len(name) > 64:
        fail(path, 1, "name longer than 64 chars")

    if not desc:
        fail(path, 1, "frontmatter missing 'description'")
    else:
        if len(desc) > MAX_DESC:
            fail(path, 1, f"description {len(desc)} chars > {MAX_DESC}")
        low = desc.lower()
        if not any(k in low for k in ("use when", "use on", "use to", "use at", "use after",
                                      "use before", "use for", "use once", "use whenever",
                                      "use where", "use immediately", "use in", "use only", "use as")):
            warnings.append(f"{path.relative_to(ROOT)}:1: description has no explicit 'use when' clause")
        if not any(k in low for k in ("not for", "skip", "when not", "useless", "instead")):
            warnings.append(f"{path.relative_to(ROOT)}:1: description has no skip clause")

    for key in ("version", "author", "license"):
        if key not in meta:
            warnings.append(f"{path.relative_to(ROOT)}:1: frontmatter missing '{key}'")

    body = "\n".join(lines[body_start:]).lower()
    for section in REQUIRED_SECTIONS:
        if f"## " in body and section not in body:
            fail(path, body_start, f"missing required section: ## {section.title()}")

    if not 0 < len(lines) < MAX_LINES + 1:
        fail(path, 1, f"{len(lines)} lines, expected < {MAX_LINES}")
    elif len(lines) < MIN_LINES:
        warnings.append(f"{path.relative_to(ROOT)}:1: only {len(lines)} lines (stub?)")

    # internal links resolve (inline code spans are not links)
    scan = re.sub(r"`[^`\n]*`", "``", text)
    for m in re.finditer(r"\]\((?!https?:|#)([^)\s]+)\)", scan):
        target = m.group(1).split("#")[0]
        if not target:
            continue
        resolved = (path.parent / target).resolve()
        if not resolved.exists() and not target.startswith("javascript:"):
            fail(path, scan[: m.start()].count("\n") + 1, f"dead link: {target}")

    # handoff must name at least one skill or an explicit terminal
    hand = body.split("## handoff", 1)[-1] if "## handoff" in body else ""
    if hand and "s3x-" not in hand and "client" not in hand:
        warnings.append(f"{path.relative_to(ROOT)}:1: handoff names no next skill")

    for m in SECRET_PATTERNS:
        for hit in m[0].finditer(text):
            line = text[: hit.start()].count("\n") + 1
            warnings.append(f"{path.relative_to(ROOT)}:{line}: possible {m[1]}")

    return {
        "name": name,
        "description": desc,
        "version": meta.get("version", "0.0.0"),
        "author": meta.get("author", ""),
        "tags": meta.get("tags", []),
        "path": f"skills/{folder}/SKILL.md",
        "lines": len(lines),
    }


def write_index(entries: list[dict]) -> None:
    out = {
        "$schema": "https://json.schemastore.org/agent-skills.json",
        "name": "s3xploit",
        "version": "1.0.0",
        "license": "MIT",
        "repository": "https://github.com/masriyan/s3xploit",
        "doctrine": "OPSEC.md",
        "skills": sorted(entries, key=lambda e: e["name"]),
    }
    (ROOT / "skills.json").write_text(json.dumps(out, indent=2) + "\n", encoding="utf-8")


def check_index(entries: list[dict]) -> None:
    idx_path = ROOT / "skills.json"
    if not idx_path.exists():
        errors.append("skills.json: missing")
        return
    try:
        idx = json.loads(idx_path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        errors.append(f"skills.json: invalid JSON ({e})")
        return
    listed = {s["name"] for s in idx.get("skills", [])}
    actual = {e["name"] for e in entries}
    for missing in sorted(actual - listed):
        errors.append(f"skills.json: '{missing}' missing from index")
    for extra in sorted(listed - actual):
        errors.append(f"skills.json: '{extra}' listed but no folder")
    if len(idx.get("skills", [])) != len(entries):
        errors.append("skills.json: entry count mismatch")

    cat = ROOT / "SKILLS.md"
    if cat.exists():
        cat_text = cat.read_text(encoding="utf-8")
        for name in actual:
            if f"skills/{name}/" not in cat_text:
                errors.append(f"SKILLS.md: '{name}' not in catalog")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--installed", type=Path, help="validate an installed copy")
    ap.add_argument("--write-index", action="store_true")
    ap.add_argument("--strict", action="store_true", help="treat warnings as errors")
    args = ap.parse_args()

    base = args.installed.resolve() if args.installed else SKILLS
    if not base.is_dir():
        print(f"no skill directory: {base}", file=sys.stderr)
        return 1

    global ROOT
    root_override = base.parent if args.installed else SKILLS.parent
    ROOT = root_override

    paths = sorted(base.glob("*/SKILL.md"))
    if not paths:
        print(f"no SKILL.md under {base}", file=sys.stderr)
        return 1

    entries = [e for p in paths if (e := check_skill(p))]
    seen: dict[str, str] = {}
    for e in entries:
        if e["name"] in seen:
            errors.append(f"skills.json: duplicate name '{e['name']}'")
        seen[e["name"]] = e["path"]

    if args.write_index and not args.installed:
        write_index(entries)
    if not args.installed:
        check_index(entries)
        for f in ("OPSEC.md", "README.md", "LICENSE", "SKILLS.md", "skills.json"):
            if not (ROOT / f).exists():
                errors.append(f"{f}: missing")

    for w in warnings:
        print(f"WARN  {w}")
    for e in errors:
        print(f"FAIL  {e}")
    print(f"\n{len(paths)} skills checked, {len(errors)} errors, {len(warnings)} warnings")
    if errors or (args.strict and warnings):
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
