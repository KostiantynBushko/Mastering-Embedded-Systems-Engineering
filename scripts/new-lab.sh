#!/usr/bin/env bash
#
# new-lab.sh - create a new lab directory with a README template.
#
# Usage: new-lab.sh <module-number> <title>
# Example: new-lab.sh 05 "Build a core-image-minimal root filesystem"

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LAB_DIR="${ROOT}/labs"

if [ "$#" -ne 2 ]; then
    echo "usage: $(basename "$0") <module-number> <title>" >&2
    exit 1
fi

module="$1"
title="$2"

if ! printf '%s' "$module" | grep -qE '^[0-9]{2}$'; then
    echo "error: module number must be two digits, e.g. 05" >&2
    exit 1
fi

# Slug: lowercase, non-alphanumerics -> hyphen, collapse repeats, trim.
slug="$(printf '%s' "$title" \
    | tr '[:upper:]' '[:lower:]' \
    | sed -e 's/[^a-z0-9]\{1,\}/-/g' -e 's/^-//' -e 's/-$//')"

if [ -z "$slug" ]; then
    echo "error: title produced an empty slug" >&2
    exit 1
fi

# Next lab index within the module.
next=1
for d in "$LAB_DIR"/lab-"${module}"-*/; do
    [ -d "$d" ] || continue
    suffix="$(basename "$d")"
    num="${suffix##*-}"
    num="${num%%-*}"
    if [ "$num" -ge "$next" ] 2>/dev/null; then
        next=$((num + 1))
    fi
done

lab_id="$(printf 'lab-%s-%02d-%s' "$module" "$next" "$slug")"
lab_path="${LAB_DIR}/${lab_id}"

if [ -e "$lab_path" ]; then
    echo "error: lab already exists: ${lab_path}" >&2
    exit 1
fi

mkdir -p "$lab_path"

cat > "${lab_path}/README.md" <<EOF
# ${title}

**Module:** ${module}
**Lab:** ${module}-${next}

## Goal

<!-- What you will be able to do after completing this lab. -->

## Prerequisites

<!-- Hardware, host tools, and prior labs required. -->

- Host: Linux with \`docker\`, \`make\`, \`git\`
- Prior labs: TBD

## Steps

<!-- Numbered. Each step: exact command, then expected output. -->

### 1. Setup

\`\`\`shell
# commands
\`\`\`

### 2. Implementation

\`\`\`shell
# commands
\`\`\`

## Verification

<!-- How to prove it worked. Concrete, checkable assertions. -->

- [ ] Check 1
- [ ] Check 2

## Findings

<!-- Leave this section blank. Fill it in after you complete the lab:
     what you measured, what broke, how you diagnosed it, and the fix. -->

## Cleanup

\`\`\`shell
# commands to undo everything above
\`\`\`
EOF

printf 'created: %s\n' "${lab_path#"${ROOT}/"}"
