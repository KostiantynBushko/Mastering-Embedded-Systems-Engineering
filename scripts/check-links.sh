#!/usr/bin/env bash
#
# check-links.sh - verify that every relative link in the Markdown files points
# at something that exists.
#
# Exits non-zero if any link is broken.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

broken=0
checked=0

# Collect markdown files, skipping generated/vendor paths.
while IFS= read -r file; do
    # Extract markdown links: [text](target)
    # Skip images, absolute URLs, mailto:, and pure anchors.
    while IFS= read -r target; do
        [ -n "$target" ] || continue
        case "$target" in
            http://*|https://*|mailto:*|ftp://*|\#*) continue ;;
        esac

        # Strip any anchor and query part.
        path="${target%%#*}"
        path="${path%%\?*}"
        [ -n "$path" ] || continue

        checked=$((checked + 1))
        dir="$(dirname "$file")"
        if [ ! -e "${dir}/${path}" ]; then
            printf 'BROKEN: %s -> %s\n' "$file" "$target"
            broken=$((broken + 1))
        fi
    done < <(grep -oE '\]\(([^)]+)\)' "$file" 2>/dev/null \
             | sed -E 's/^\]\(//; s/\)$//' || true)
done < <(find . -type f -name '*.md' \
         -not -path './.git/*' \
         -not -path './node_modules/*' \
         | sort)

printf 'checked %d link(s), %d broken\n' "$checked" "$broken"

if [ "$broken" -ne 0 ]; then
    exit 1
fi
