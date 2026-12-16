#!/usr/bin/env bash
set -eo pipefail

cd "$(dirname "$0")"

if [ ! -d work/.git ]; then
  echo "work/ not found. Run ./setup.sh first." >&2
  exit 1
fi

printf "Patch name: "
read -r name
# Spaces become dashes; drop anything that isn't letters, digits, . _ -
name=$(printf '%s' "$name" | tr ' ' '-' | tr -cd 'A-Za-z0-9._-')
if [ -z "$name" ]; then
  echo "Empty name, aborting." >&2
  exit 1
fi

cd work
git add -A
if git diff --cached --quiet; then
  echo "No changes in work/, nothing to save."
  exit 1
fi

count=0
for f in ../patches/*.patch; do
  [ -e "$f" ] && count=$((count + 1))
done

num=$(printf '%03d' $((count + 1)))
patch_name="${num}-${name}.patch"

git diff --cached --binary > "../patches/$patch_name"
git -c user.name=patch -c user.email=patch@localhost \
  commit -q -m "patch: $patch_name"

echo "Saved patches/$patch_name"
