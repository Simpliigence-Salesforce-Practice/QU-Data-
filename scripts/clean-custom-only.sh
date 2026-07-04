#!/usr/bin/env bash
#
# clean-custom-only.sh
# -----------------------------------------------------------------------------
# Strips a full-org metadata retrieve down to "just our custom work".
# Removes managed-package components, untouched standard objects, and standard
# value sets, while KEEPING every custom object, every custom field/rule you
# added onto standard objects, and all your Apex / LWC / flows / config.
#
# WHEN TO USE
#   After refreshing the full org into the repo, e.g.:
#     sf project retrieve start --manifest manifest/full-org-package.xml --target-org qUAT
#   ...then run this to regenerate the clean view.
#
# HOW TO RUN (from the project root, in Git Bash):
#     bash scripts/clean-custom-only.sh
#
# It stages all removals with `git rm`, so afterwards just:
#     git commit -m "Refresh clean custom-only view"
#     git push
#
# The full snapshot is always safe on the `full-org-backup` branch, so anything
# this removes can be recovered from there.
# -----------------------------------------------------------------------------
set -uo pipefail

D="force-app/main/default"
OBJ="$D/objects"

if [ ! -d "$D" ]; then
  echo "ERROR: run this from the project root (can't find $D)." >&2
  exit 1
fi

before=$(git ls-files | wc -l)

# --- 1) Determine managed-package namespaces --------------------------------
# Start from the installed packages present in the retrieve, plus known
# Salesforce-internal prefixes that are never our work.
NS=$(ls "$OBJ/../installedPackages/" 2>/dev/null | sed 's/\.installedPackage-meta\.xml//' | tr '\n' '|')
NS="${NS}sfdcInternalInt|sfdc_checkout|etc4ae"       # internal, never editable
NS_RE="^($(echo "$NS" | sed 's/|$//'))__"            # e.g. ^(dfsle|OIQ|...)__
echo "Managed namespaces treated as non-custom: ${NS%|}"

# --- 2) Build the KEEP set of object folders --------------------------------
# Keep any object folder that carries our work: a custom (__c) field, or any
# validation rule / record type / field set / web link / compact layout.
tmp_keep=$(mktemp); tmp_all=$(mktemp); tmp_remove=$(mktemp)
find "$OBJ" -type f \
     \( -name '*__c.field-meta.xml' \
        -o -path '*/validationRules/*' \
        -o -path '*/recordTypes/*' \
        -o -path '*/fieldSets/*' \
        -o -path '*/webLinks/*' \
        -o -path '*/compactLayouts/*' \) -printf '%P\n' 2>/dev/null \
  | sed 's|/.*||' | sort -u > "$tmp_keep"

# Custom-named objects (__c/__mdt/__e/__b) are always kept.
ls -d "$OBJ"/*/ 2>/dev/null | xargs -n1 basename | sort -u > "$tmp_all"
grep -E '__(c|mdt|e|b)$' "$tmp_all" >> "$tmp_keep"
sort -u "$tmp_keep" -o "$tmp_keep"

# Removal candidates = every object folder NOT in the keep set.
comm -23 "$tmp_all" "$tmp_keep" > "$tmp_remove"

# --- 3) Remove untouched standard object folders ----------------------------
removed_objs=0
while read -r o; do
  [ -n "$o" ] || continue
  if git rm -r --quiet "$OBJ/$o" 2>/dev/null; then
    removed_objs=$((removed_objs + 1))
  fi
done < "$tmp_remove"

# --- 4) Remove managed-package files anywhere in the tree -------------------
find "$D" -type f -printf '%p\n' 2>/dev/null \
  | grep -E "/($(echo "$NS" | sed 's/|$//'))__" \
  | while read -r f; do git rm --quiet "$f" 2>/dev/null; done

# --- 5) Remove standard value sets and the managed-package list -------------
git rm -r --quiet "$D/standardValueSets" \
                  "$D/standardValueSetTranslations" \
                  "$D/installedPackages" 2>/dev/null || true

# --- Report -----------------------------------------------------------------
after=$(git ls-files | wc -l)
echo
echo "Removed untouched standard objects : $removed_objs"
echo "Tracked files before               : $before"
echo "Tracked files after                : $after"
echo "Total files removed                : $((before - after))"
echo
echo "Done. Review with 'git status', then commit & push."

rm -f "$tmp_keep" "$tmp_all" "$tmp_remove"
