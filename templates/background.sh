#!/usr/bin/env bash
set -euo pipefail
root=/opt/kueue-labs
mkdir -p "$root" /var/log/kueue-labs
trap 'echo "[FAIL] Lab bootstrap failed" > "$root/error"' ERR
base64 -d <<'ARCHIVE' | tar xz -C "$root"
