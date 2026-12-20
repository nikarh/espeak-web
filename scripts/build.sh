#!/usr/bin/env bash
# Builds the release binary for the vacuum: armv7, static (musl), small (std rebuilt with the release profile,
# without panic location details), with the list of crates it is made of embedded by cargo auditable. Then checks it is
# static and carries that list, and writes its SBOM next to it.
#
#   scripts/build.sh [output dir]
#
# Needs the tools of mise.toml and the toolchain of rust-toolchain.toml.
set -euo pipefail
cd "$(dirname "$0")/.."
target=armv7-unknown-linux-musleabihf
out=${1:-target/$target/release}
binary=target/$target/release/espeak-web

RUSTFLAGS="-Zlocation-detail=none" cargo auditable zigbuild --locked --release --target "$target" \
  -Z build-std=std,panic_abort

export LC_ALL=C
grep -q ' \.dep-v0 ' <<<"$(readelf -SW "$binary")" || { echo "$binary has no list of crates (cargo auditable)" >&2; exit 1; }
if grep -q '(NEEDED)' <<<"$(readelf -dW "$binary")" || grep -q 'program interpreter' <<<"$(readelf -lW "$binary")"; then
  echo "$binary is not static" >&2
  exit 1
fi
grep -q 'Machine:.*ARM$' <<<"$(readelf -hW "$binary")" || { echo "$binary is not an ARM binary" >&2; exit 1; }

mkdir -p "$out"
[[ "$binary" -ef "$out/espeak-web" ]] || install -m 0755 "$binary" "$out/espeak-web"
SYFT_CHECK_FOR_APP_UPDATE=false syft scan -q "file:$out/espeak-web" -o "spdx-json=$out/espeak-web.spdx.json"
jq -e 'any(.packages[]; .name == "tiny_http")' "$out/espeak-web.spdx.json" >/dev/null \
  || { echo "$out/espeak-web.spdx.json doesn't list the crates" >&2; exit 1; }
ls -l "$out/espeak-web" "$out/espeak-web.spdx.json"
