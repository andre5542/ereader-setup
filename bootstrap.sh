#!/usr/bin/env bash
# Clone the component repos listed in components.txt into ./components/.
# usage: ./bootstrap.sh            clone or update everything
#        ./bootstrap.sh crossink   only the named components
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p components
while read -r name url ref; do
  [[ -z "${name:-}" || "$name" == \#* ]] && continue
  if [[ $# -gt 0 && ! " $* " == *" $name "* ]]; then continue; fi
  dir="components/$name"
  if [[ -d "$dir/.git" ]]; then
    echo "update $name"
    git -C "$dir" fetch --quiet origin "$ref" && git -C "$dir" checkout --quiet "$ref" && git -C "$dir" pull --quiet --ff-only
  else
    echo "clone  $name ($ref)"
    git clone --quiet -b "$ref" "$url" "$dir"
  fi
done < components.txt
echo "Done. Next steps: docs/setup.md"
