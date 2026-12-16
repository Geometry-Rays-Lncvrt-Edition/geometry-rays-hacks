#!/usr/bin/env bash
set -eo pipefail

cd "$(dirname "$0")"
. ./config.sh

if [ -d work ]; then
  echo "work/ already exists. Run 'rm -rf work' first to start over." >&2
  exit 1
fi

echo "Cloning $UPSTREAM_URL ($UPSTREAM_REF) into work/ ..."
git clone --quiet --branch "$UPSTREAM_REF" "$UPSTREAM_URL" work
cd work

for p in ../patches/*.patch; do
  [ -e "$p" ] || continue
  name=$(basename "$p")
  echo "Applying $name"
  if ! git apply --whitespace=nowarn "$p"; then
    echo "Failed to apply $name" >&2
    exit 1
  fi
  git add -A
  git -c user.name=patch -c user.email=patch@localhost \
    commit -q -m "patch: $name"
done

echo "Done. Edit files in work/, then run ./finish.sh to save a patch."
