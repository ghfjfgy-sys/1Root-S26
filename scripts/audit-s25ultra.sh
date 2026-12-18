#!/usr/bin/env bash
# Read-only Galaxy S25 Ultra identity and firmware audit.
# This script only reads Android properties through ADB. It does not modify the device.
set -euo pipefail

ADB_BIN="${ADB:-adb}"
SERIAL_ARGS=()
if [[ -n "${ANDROID_SERIAL:-}" ]]; then
  SERIAL_ARGS=(-s "$ANDROID_SERIAL")
fi

if ! command -v "$ADB_BIN" >/dev/null 2>&1; then
  echo "ERROR: adb was not found. Install Android Platform Tools first." >&2
  exit 2
fi

if ! "$ADB_BIN" "${SERIAL_ARGS[@]}" get-state >/dev/null 2>&1; then
  echo "ERROR: No authorized ADB device. Enable USB debugging and authorize this computer." >&2
  exit 3
fi

getprop_value() {
  "$ADB_BIN" "${SERIAL_ARGS[@]}" shell getprop "$1" 2>/dev/null | tr -d '\r' | head -n 1
}

MODEL="$(getprop_value ro.product.model)"
DEVICE="$(getprop_value ro.product.device)"
PRODUCT="$(getprop_value ro.build.product)"
BUILD="$(getprop_value ro.build.display.id)"
FINGERPRINT="$(getprop_value ro.build.fingerprint)"
ANDROID="$(getprop_value ro.build.version.release)"
SDK="$(getprop_value ro.build.version.sdk)"
PATCH="$(getprop_value ro.build.version.security_patch)"
BOOTLOADER="$(getprop_value ro.bootloader)"
BASEBAND="$(getprop_value gsm.version.baseband)"
KERNEL="$("$ADB_BIN" "${SERIAL_ARGS[@]}" shell uname -r 2>/dev/null | tr -d '\r' | head -n 1)"
SELINUX="$("$ADB_BIN" "${SERIAL_ARGS[@]}" shell getenforce 2>/dev/null | tr -d '\r' | head -n 1)"

printf '%s\n' "=== Read-only device audit ==="
printf 'Model: %s\nDevice: %s\nProduct: %s\nAndroid: %s (SDK %s)\nBuild: %s\nSecurity patch: %s\nBootloader: %s\nBaseband: %s\nKernel: %s\nSELinux: %s\nFingerprint: %s\n' \
  "$MODEL" "$DEVICE" "$PRODUCT" "$ANDROID" "$SDK" "$BUILD" "$PATCH" "$BOOTLOADER" "$BASEBAND" "$KERNEL" "$SELINUX" "$FINGERPRINT"

if [[ "$MODEL" != "SM-S938B" ]]; then
  echo "RESULT: MODEL_MISMATCH (expected SM-S938B)"
  exit 10
fi

if [[ "$BUILD" == *"S938BXXSEDZL1"* || "$FINGERPRINT" == *"S938BXXSEDZL1"* || "$BOOTLOADER" == *"S938BXXSEDZL1"* ]]; then
  echo "RESULT: DEVICE_AND_FIRMWARE_MATCH_USER_REPORTED_BUILD"
  echo "NOTE: This confirms identity/build strings only; it does not establish root or kernel compatibility."
else
  echo "RESULT: DEVICE_MATCH_FIRMWARE_DIFFERENT_OR_UNCONFIRMED"
  echo "NOTE: Compare the reported build, bootloader and kernel with the device's About phone screen."
fi

if [[ "$SELINUX" != "Enforcing" ]]; then
  echo "WARNING: SELinux is not Enforcing; investigate device state before any experiments."
fi
