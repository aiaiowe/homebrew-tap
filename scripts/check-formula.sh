#!/bin/sh
# SPDX-FileCopyrightText: 2026 The AIAIOWE authors
# SPDX-License-Identifier: AGPL-3.0-only
#
# Check this tap: signed history since the genesis commit that aiaiowe/sensor
# pins, and that the formula is exactly what the signed release generates.
# Needs git, go, curl and ssh-keygen.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
formula=$root/Formula/aiaiowe-sensor.rb
if [ ! -f "$formula" ]; then echo "no formula yet: nothing to check"; exit 0; fi

tmp=$(mktemp -d)
trap 'rm -rf "${tmp:?}"' EXIT
git clone -q https://github.com/aiaiowe/sensor "$tmp/sensor"
(cd "$tmp/sensor" && go run ./cmd/trustcheck -repo "$root" -genesis "$(cat release/tap-genesis)")

tag=$(sed -n 's#.*/releases/download/\(v[0-9.]*\)/SHA256SUMS"$#\1#p' "$formula")
case "$tag" in v[0-9]*.[0-9]*.[0-9]*) ;; *) echo "no release tag in the formula" >&2; exit 1 ;; esac
mkdir "$tmp/gen" "$tmp/rel"
for f in formula.sh release_signers; do git -C "$tmp/sensor" show "$tag:release/$f" > "$tmp/gen/$f"; done
for f in SHA256SUMS SHA256SUMS.sig; do
  curl -fsSL --proto '=https' -o "$tmp/rel/$f" "https://github.com/aiaiowe/sensor/releases/download/$tag/$f"
done
sh "$tmp/gen/formula.sh" "$tmp/rel" > "$tmp/want.rb"
cmp "$tmp/want.rb" "$formula" || { echo "the formula is not what $tag generates" >&2; exit 1; }
echo "formula: OK, generated from the signed $tag"
