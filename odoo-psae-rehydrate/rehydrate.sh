#!/usr/bin/env bash
# Re-clone all repos listed in manifest.tsv into ~/ODOO/src/odoo-psae.
# Idempotent: skips repos that already exist.
# Manifest columns (tab-separated): relative_path<TAB>origin_url<TAB>branch
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
MANIFEST="$SCRIPT_DIR/manifest.tsv"
TARGET="${1:-$HOME/ODOO/src/odoo-psae}"

if [[ ! -f "$MANIFEST" ]]; then
    echo "rehydrate: manifest not found at $MANIFEST" >&2
    exit 1
fi

mkdir -p "$TARGET"
cd "$TARGET"

total=$(wc -l < "$MANIFEST")
i=0
cloned=0
skipped=0
failed=()

while IFS=$'\t' read -r repo_path url branch; do
    i=$((i+1))
    rel="${repo_path#./}"
    name=$(basename "$rel")

    if [[ "$url" == "NO_REMOTE" ]]; then
        printf '[%3d/%d] SKIP   %s (no remote)\n' "$i" "$total" "$rel"
        skipped=$((skipped+1))
        continue
    fi

    if [[ -d "$rel/.git" ]]; then
        printf '[%3d/%d] EXISTS %s\n' "$i" "$total" "$rel"
        skipped=$((skipped+1))
        continue
    fi

    printf '[%3d/%d] CLONE  %s\n' "$i" "$total" "$rel"
    mkdir -p "$(dirname "$rel")"

    if git clone --quiet "$url" "$rel"; then
        cloned=$((cloned+1))
        if [[ "$branch" != "DETACHED" && "$branch" != "HEAD" ]]; then
            if ! (cd "$rel" && git checkout --quiet "$branch" 2>/dev/null); then
                echo "         WARN: branch '$branch' not found on remote, staying on default"
            fi
        fi
    else
        failed+=("$rel	$url")
    fi
done < "$MANIFEST"

echo ""
echo "Rehydrate summary:"
echo "  total:   $total"
echo "  cloned:  $cloned"
echo "  skipped: $skipped"
echo "  failed:  ${#failed[@]}"

if (( ${#failed[@]} )); then
    echo ""
    echo "Failed repos (likely SSH/permission issues — verify GitHub access):"
    printf '  %s\n' "${failed[@]}"
    exit 2
fi
