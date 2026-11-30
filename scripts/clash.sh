#!/bin/bash
set -euo pipefail

echo "Start Clash Core Download !"
echo "Current Path: $PWD"

CORE_DIR="files/etc/openclash/core"
mkdir -p "$CORE_DIR"

wget -qO clash-linux-amd64.tar.gz \
  https://raw.githubusercontent.com/vernesong/OpenClash/core/master/meta/clash-linux-amd64.tar.gz
tar -zxvf clash-linux-amd64.tar.gz
mv -f clash "${CORE_DIR}/clash_meta"
chmod +x "${CORE_DIR}/clash_meta"
rm -f clash-linux-amd64.tar.gz
