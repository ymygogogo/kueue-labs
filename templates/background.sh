#!/usr/bin/env bash
set -euo pipefail
root=/opt/kueue-labs
mkdir -p "$root" /var/log/kueue-labs
trap 'echo "Bootstrap failed / 工具准备失败" > "$root/error"' ERR
base64 -d <<'ARCHIVE' | tar xz -C "$root"
