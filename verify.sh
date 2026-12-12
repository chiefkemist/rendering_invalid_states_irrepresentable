#!/usr/bin/env bash
set -euo pipefail

LANG_FILTER="${1:-all}"

verify_ts() {
  echo "================ TYPESCRIPT (Bun + tsc) ================"
  for f in src/typescript/*_bad.ts src/typescript/*_good.ts; do
    echo ">>> CHECK + RUN: $f"
    bun run check:file "$f"
    bun run "$f"
  done
  for f in src/typescript/*_good_fail.ts; do
    echo ">>> EXPECT COMPILE ERROR: $f"
    if bun run check:file "$f" >/dev/null 2>&1; then
      echo "ERROR: $f unexpectedly passed type-checking!"
      exit 1
    else
      echo "    OK — rejected at compile time"
    fi
  done
}

verify_mojo() {
  echo "================ MOJO (Pixi) ================"
  for f in src/mojo/*_bad.mojo src/mojo/*_good.mojo; do
    echo ">>> RUN: $f"
    pixi run mojo run "$f"
  done
  for f in src/mojo/*_good_fail.mojo; do
    echo ">>> EXPECT COMPILE ERROR: $f"
    if pixi run mojo run "$f" >/dev/null 2>&1; then
      echo "ERROR: $f unexpectedly compiled!"
      exit 1
    else
      echo "    OK — rejected at compile time"
    fi
  done
}

verify_rust() {
  echo "================ RUST (rustc) ================"
  mkdir -p /tmp/rust_demos
  for f in src/rust/*_bad.rs src/rust/*_good.rs; do
    local name
    name="$(basename "$f" .rs)"
    echo ">>> COMPILE + RUN: $f"
    rustc "$f" -o "/tmp/rust_demos/$name"
    "/tmp/rust_demos/$name"
  done
  for f in src/rust/*_good_fail.rs; do
    echo ">>> EXPECT COMPILE ERROR: $f"
    if rustc --emit=metadata -o /tmp/rust_demos/fail.rmeta "$f" >/dev/null 2>&1; then
      echo "ERROR: $f unexpectedly compiled!"
      exit 1
    else
      echo "    OK — rejected at compile time"
    fi
  done
}

verify_zig() {
  echo "================ ZIG (zig) ================"
  for f in src/zig/*_bad.zig src/zig/*_good.zig; do
    echo ">>> RUN: $f"
    zig run "$f"
  done
  for f in src/zig/*_good_fail.zig; do
    echo ">>> EXPECT COMPILE ERROR: $f"
    if zig build-exe -fno-emit-bin "$f" >/dev/null 2>&1; then
      echo "ERROR: $f unexpectedly compiled!"
      exit 1
    else
      echo "    OK — rejected at compile time"
    fi
  done
}

case "$LANG_FILTER" in
  ts|typescript) verify_ts ;;
  mojo) verify_mojo ;;
  rust) verify_rust ;;
  zig) verify_zig ;;
  all)
    verify_ts
    verify_mojo
    verify_rust
    verify_zig
    echo "ALL 60 DEMOS ACROSS 4 LANGUAGES VERIFIED!"
    ;;
  *)
    echo "Usage: $0 [all|ts|mojo|rust|zig]"
    exit 1
    ;;
esac
