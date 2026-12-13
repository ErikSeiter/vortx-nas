#!/usr/bin/env bash
# Build the Rust `stremiox-core` FFI crate for tvOS DEVICES only and package it as an .xcframework.
# This is the trimmed twin of build-core-xcframework.sh for the NAS-only tvOS build (SeiterTV): no
# simulator, iOS or macOS slices, so it builds in a fraction of the time.
# Requires: Rust nightly + rust-src (tvOS is a tier-3 target, so std is built from source), Xcode.
set -euo pipefail
cd "$(dirname "$0")/../core"
echo "build-core-xcframework-tvos: in $(pwd), cargo: $(command -v cargo || echo none)"
# cargo/rustup are already on PATH on CI (and sourcing rustup's env file silently ended the script there).
set -x

BUILDSTD="-Z build-std=std,panic_abort"
LIB="libstremiox_core.a"
OUT="../app/Vendor/StremioXCore.xcframework"   # Vendor/ is gitignored; produced by this script

echo "▸ tvOS device (aarch64-apple-tvos)"
SDKROOT="$(xcrun --sdk appletvos --show-sdk-path)" \
  cargo +nightly build $BUILDSTD --target aarch64-apple-tvos --release

echo "▸ packaging $OUT"
rm -rf "$OUT"
xcodebuild -create-xcframework \
  -library "target/aarch64-apple-tvos/release/$LIB" -headers include \
  -output "$OUT"
echo "OK: $OUT (tvOS device slice only)"
