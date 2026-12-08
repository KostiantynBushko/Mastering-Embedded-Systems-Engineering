#!/usr/bin/env python3
"""gen-toc.py - insert or refresh the 'Table of contents' section of a note.

Usage:
    gen-toc.py [options] [path ...]

With no path, every Markdown file under modules/ is processed.

The TOC lists the '##' and '###' headings of the document, in order, with
GitHub-style anchors. Headings inside fenced code blocks are ignored.

Options:
    --max-level N   deepest heading level to include (default: 3)
    --check         report what would change, without writing
"""

import re
import sys
import pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent

FENCE_RE = re.compile(r"^\s{0,3}(`{3,}|~{3,})")
HEADING_RE = re.compile(r"^(#{1,6})\s+(.*?)\s*#*\s*$")
# Punctuation that GitHub strips when it builds an anchor, except '-' and '_'.
PUNCT_RE = re.compile(r"""[!"#$%&'()*+,./:;<=>?@\[\\\]^`{|}~]""")
TOC_HEADING = "Table of contents"


def slugify(text):
    """Build a GitHub anchor slug from heading text."""
    text = text.strip().lower()
    text = PUNCT_RE.sub("", text)
    return re.sub(r"\s+", "-", text)


def parse_headings(lines):
    """Return [(level, title, anchor)] for headings outside fenced code blocks."""
    headings = []
    in_fence = False
    fence_marker = ""
    seen = {}

    for line in lines:
        fence = FENCE_RE.match(line)
        if fence:
            marker = fence.group(1)
            if not in_fence:
                in_fence = True
                fence_marker = marker[0]
            elif marker[0] == fence_marker:
                in_fence = False
                fence_marker = ""
            continue
        if in_fence:
            continue

        heading = HEADING_RE.match(line)
        if not heading:
            continue

        level = len(heading.group(1))
        title = heading.group(2)
        base = slugify(title)
        count = seen.get(base, 0)
        seen[base] = count + 1
        headings.append((level, title, base if count == 0 else f"{base}-{count}"))

    return headings


def build_toc(headings, max_level):
    """Render the TOC list, skipping the document title and the TOC heading."""
    entries = []
    for level, title, anchor in headings:
        if level < 2 or level > max_level:
            continue
        if title.strip().lower() == TOC_HEADING.lower():
            continue
        indent = "  " * (level - 2)
        entries.append(f"{indent}- [{title}](#{anchor})")
    return entries


def find_insert_point(lines):
    """Index of the line that follows the intro paragraph after the H1."""
    index = 0
    while index < len(lines) and not HEADING_RE.match(lines[index]):
        if lines[index].strip():
            break
        index += 1
    if index >= len(lines) or not HEADING_RE.match(lines[index]):
        return 0
    index += 1
    while index < len(lines) and not lines[index].strip():
        index += 1
    if index < len(lines) and HEADING_RE.match(lines[index]):
        return index
    while index < len(lines) and lines[index].strip():
        index += 1
    return index


def strip_existing_toc(lines):
    """Drop a previously generated TOC block so it can be regenerated."""
    out = []
    index = 0
    while index < len(lines):
        heading = HEADING_RE.match(lines[index])
        if heading and len(heading.group(1)) == 2 \
                and heading.group(2).strip().lower() == TOC_HEADING.lower():
            index += 1
            while index < len(lines):
                inner = HEADING_RE.match(lines[index])
                if inner and len(inner.group(1)) <= 2:
                    break
                index += 1
            while out and not out[-1].strip():
                out.pop()
            out.append("")
            continue
        out.append(lines[index])
        index += 1
    return out


def render(text, max_level):
    """Return the document with a fresh TOC section, or None if not possible."""
    lines = strip_existing_toc(text.split("\n"))
    toc = build_toc(parse_headings(lines), max_level)
    if not toc:
        return None

    position = find_insert_point(lines)
    before = lines[:position]
    while before and not before[-1].strip():
        before.pop()
    after = lines[position:]
    while after and not after[0].strip():
        after.pop(0)

    new_lines = before + ["", f"## {TOC_HEADING}", ""] + toc + [""] + after
    new_text = re.sub(r"\n{3,}", "\n\n", "\n".join(new_lines))
    if not new_text.endswith("\n"):
        new_text += "\n"
    return new_text


def main(argv):
    max_level = 3
    check_only = False
    paths = []

    args = argv[1:]
    while args:
        arg = args.pop(0)
        if arg == "--max-level":
            max_level = int(args.pop(0))
        elif arg == "--check":
            check_only = True
        else:
            paths.append(arg)

    if not paths:
        paths = [str(ROOT / "modules")]

    files = []
    for entry in paths:
        path = pathlib.Path(entry)
        if not path.is_absolute():
            path = ROOT / path
        if path.is_dir():
            files.extend(sorted(path.rglob("*.md")))
        elif path.is_file():
            files.append(path)
        else:
            print(f"error: no such file or directory: {entry}", file=sys.stderr)
            return 1

    changed = 0
    for file in files:
        original = file.read_text(encoding="utf-8")
        updated = render(original, max_level)
        if updated is None:
            print(f"skip   {file.relative_to(ROOT)}: no headings")
            continue
        if updated == original:
            print(f"ok     {file.relative_to(ROOT)}")
            continue
        changed += 1
        if check_only:
            print(f"stale  {file.relative_to(ROOT)}")
            continue
        file.write_text(updated, encoding="utf-8")
        print(f"toc    {file.relative_to(ROOT)}")

    if check_only and changed:
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
