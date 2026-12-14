#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LA="$ROOT/third_party/open-la500"
OUT="${1:-/tmp/la500_smoke}"
mkdir -p "$OUT"
iverilog -DSIMU -I"$LA" -o "$OUT/smoke.vvp" "$LA"/*.v "$ROOT/htest/tb_smoke.v"
vvp "$OUT/smoke.vvp" | grep -q "LA500_SMOKE_OK"
