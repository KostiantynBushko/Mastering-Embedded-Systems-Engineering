#!/usr/bin/env bash
#
# check-paths.sh - verify that no hardcoded user home directory appears in the
# repository content.
#
# Notes and scripts must stay portable between machines, so a path into a
# home directory is written with the "~" shorthand rather than as an absolute
# path under a particular account.
#
# Exits non-zero if a hardcoded home directory is found.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

# Linux and macOS home directories. The character before the path must not be
# part of a longer word, and the trailing slash is optional.
PATTERN='(^|[^[:alnum:]_.-])/(home|Users)/[A-Za-z0-9._-]+/?'

# Windows home directories, e.g. a drive letter followed by Users.
WIN_PATTERN='[A-Za-z]:\\Users\\[A-Za-z0-9._-]+'

# Inspect everything that could be committed: tracked files plus new files
# that are not ignored. Local workspace state stays out of the way.
if git rev-parse --git-dir >/dev/null 2>&1; then
    mapfile -t files < <(git ls-files --cached --others --exclude-standard)
else
    mapfile -t files < <(find . -type f \
        -not -path './.git/*' \
        -not -path './node_modules/*' \
        | sed 's|^\./||' \
        | sort)
fi

found=0
for file in "${files[@]}"; do
    [ -f "$file" ] || continue
    while IFS= read -r hit; do
        printf 'HOMEDIR: %s -> %s\n' "$file" "$hit"
        found=$((found + 1))
    done < <(grep -nE "$PATTERN|$WIN_PATTERN" "$file" 2>/dev/null || true)
done

printf 'checked %d file(s), %d hardcoded home path(s)\n' "${#files[@]}" "$found"

if [ "$found" -ne 0 ]; then
    exit 1
fi
