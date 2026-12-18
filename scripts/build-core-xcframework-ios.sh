#!/usr/bin/env bash
# Build the Rust `stremiox-core` FFI crate for iOS/iPadOS DEVICES only and package it as an .xcframework.
# Trimmed twin of build-core-xcframework.sh for the NAS-only iPad build (SeiterPad): no simulator, tvOS or
# macOS slices. iOS is a tier-2 Rust target, so its std is prebuilt (no -Z build-std).
# Requires: Rust nightly, Xcode.
set -euo pipefail
cd "$(dirname "$0")/../core"
echo "build-core-xcframework-ios: in $(pwd), cargo: $(command -v cargo || echo none)"
set -x

LIB="libstremiox_core.a"
OUT="../app/Vendor/StremioXCore.xcframework"   # Vendor/ is gitignored; produced by this script

rustup +nightly target add aarch64-apple-ios

echo "▸ iOS device (aarch64-apple-ios)"
SDKROOT="$(xcrun --sdk iphoneos --show-sdk-path)" \
  cargo +nightly build --target aarch64-apple-ios --release

echo "▸ packaging $OUT"
rm -rf "$OUT"
xcodebuild -create-xcframework \
  -library "target/aarch64-apple-ios/release/$LIB" -headers include \
  -output "$OUT"
echo "OK: $OUT (iOS device slice only)"
