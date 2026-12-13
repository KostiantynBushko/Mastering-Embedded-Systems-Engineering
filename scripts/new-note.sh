#!/usr/bin/env bash
#
# new-note.sh - create a new numbered note inside a module directory.
#
# Usage: new-note.sh <module-dir> <title>
# Example: new-note.sh 02-yocto "Add a systemd service"

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODULE_DIR="${ROOT}/modules"

if [ "$#" -ne 2 ]; then
    echo "usage: $(basename "$0") <module-dir> <title>" >&2
    exit 1
fi

module="$1"
title="$2"
target_dir="${MODULE_DIR}/${module}"

if [ ! -d "$target_dir" ]; then
    echo "error: module directory not found: ${target_dir}" >&2
    echo "available modules:" >&2
    find "$MODULE_DIR" -mindepth 1 -maxdepth 1 -type d -printf '  %f\n' 2>/dev/null | sort >&2
    exit 1
fi

# Next free number: highest existing N.*.md prefix, plus one.
next=1
for f in "$target_dir"/[0-9]*.md; do
    [ -e "$f" ] || continue
    base="$(basename "$f")"
    num="${base%%.*}"
    if [ "$num" -ge "$next" ] 2>/dev/null; then
        next=$((num + 1))
    fi
done

# Slug: lowercase, non-alphanumerics -> hyphen, collapse repeats, trim.
slug="$(printf '%s' "$title" \
    | tr '[:upper:]' '[:lower:]' \
    | sed -e 's/[^a-z0-9]\{1,\}/-/g' -e 's/^-//' -e 's/-$//')"

if [ -z "$slug" ]; then
    echo "error: title produced an empty slug" >&2
    exit 1
fi

note_path="${target_dir}/${next}.${slug}.md"

cat > "$note_path" <<EOF
# ${title}

## Objective

<!-- What the reader should be able to do after reading this note. -->

## Background

<!-- Prior knowledge needed, and the context that makes this topic matter. -->

## Approach

<!-- The main content: concepts, commands, and the reasoning behind them. -->

## Verification

<!-- How to prove the reader understood it: expected output, checks, exercise. -->

## Summary

<!-- Key takeaways, and links to the next note. -->
EOF

printf 'created: %s\n' "${note_path#"${ROOT}/"}"
