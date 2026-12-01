#!/bin/bash
set -euo pipefail

# 1. 预创建临时目录与 boot 目录，消除 TMPDIR 及 cp: cannot stat '.../root-x86/boot/.' 报错提醒
mkdir -p tmp
mkdir -p staging_dir/target-x86_64_musl/root-x86/boot

# 2. 伪装极简 OpenSSL/LibreSSL 配置文件
printf '# Minimal OpenSSL/LibreSSL config for ImmortalWrt ImageBuilder\n' > "$PWD/tmp/openssl.cnf"
export OPENSSL_CONF="$PWD/tmp/openssl.cnf"

# 3. 宿主机临时路径伪装（Mock Stubs）
CREATED_STUB_FILES=()
CREATED_STUB_DIRS=()

cleanup_host_stubs() {
  if [ "${#CREATED_STUB_FILES[@]}" -gt 0 ]; then
    for f in "${CREATED_STUB_FILES[@]}"; do
      sudo -n rm -f "$f" 2>/dev/null || true
    done
  fi
  if [ "${#CREATED_STUB_DIRS[@]}" -gt 0 ]; then
    for (( idx=${#CREATED_STUB_DIRS[@]}-1 ; idx>=0 ; idx-- )); do
      sudo -n rmdir "${CREATED_STUB_DIRS[idx]}" 2>/dev/null || true
    done
  fi
}
trap cleanup_host_stubs EXIT

setup_host_stubs() {
  if ! command -v sudo >/dev/null 2>&1 || ! sudo -n true 2>/dev/null; then
    return 0
  fi

  local stub_dirs=(
    "/lib/functions"
    "/usr/share/openclash"
  )
  local stub_files=(
    "/lib/functions.sh"
    "/lib/functions/network.sh"
    "/usr/share/openclash/log.sh"
    "/usr/share/openclash/openclash_etag.sh"
  )

  for d in "${stub_dirs[@]}"; do
    if [ ! -d "$d" ]; then
      sudo -n mkdir -p "$d"
      CREATED_STUB_DIRS+=("$d")
    fi
  done

  for f in "${stub_files[@]}"; do
    if [ ! -e "$f" ]; then
      printf '# Temporary ImageBuilder host stub\n' | sudo -n tee "$f" >/dev/null
      CREATED_STUB_FILES+=("$f")
    fi
  done
}

setup_host_stubs

# 打印目标平台与配置信息
make info

# 主配置名称
PROFILE="generic"

PACKAGES=""

# Argon 主题
PACKAGES="$PACKAGES luci-theme-argon luci-i18n-argon-config-zh-cn"

# 常用系统管理组件
PACKAGES="$PACKAGES luci-i18n-diskman-zh-cn"
PACKAGES="$PACKAGES luci-i18n-cpulimit-zh-cn"
PACKAGES="$PACKAGES luci-i18n-statistics-zh-cn"

# 常用软件服务
PACKAGES="$PACKAGES luci-app-openclash"
PACKAGES="$PACKAGES luci-i18n-passwall-zh-cn"
PACKAGES="$PACKAGES luci-i18n-nps-zh-cn luci-i18n-frpc-zh-cn"

# 常用的网络存储组件
PACKAGES="$PACKAGES luci-i18n-filemanager-zh-cn"
PACKAGES="$PACKAGES luci-i18n-hd-idle-zh-cn"
PACKAGES="$PACKAGES luci-i18n-p910nd-zh-cn"
PACKAGES="$PACKAGES luci-i18n-samba4-zh-cn"
PACKAGES="$PACKAGES luci-i18n-qbittorrent-zh-cn"
PACKAGES="$PACKAGES luci-i18n-aria2-zh-cn"
PACKAGES="$PACKAGES luci-i18n-vsftpd-zh-cn"

# Docker 组件（仅保留 dockerman）
PACKAGES="$PACKAGES luci-i18n-dockerman-zh-cn"

# VPN 类
PACKAGES="$PACKAGES luci-i18n-ipsec-vpnd-zh-cn"
PACKAGES="$PACKAGES luci-i18n-zerotier-zh-cn"

# 网络组件
PACKAGES="$PACKAGES luci-i18n-eqos-zh-cn"
PACKAGES="$PACKAGES luci-app-syncdial luci-i18n-mwan3-zh-cn"
PACKAGES="$PACKAGES luci-i18n-nlbwmon-zh-cn"

# 界面翻译补全
PACKAGES="$PACKAGES luci-i18n-package-manager-zh-cn luci-i18n-base-zh-cn luci-i18n-firewall-zh-cn"

# 内核打印驱动组件
PACKAGES="$PACKAGES kmod-usb-printer kmod-lp"

# 终端与运维工具
PACKAGES="$PACKAGES zsh"
PACKAGES="$PACKAGES vim-fuller"
PACKAGES="$PACKAGES lrzsz"
PACKAGES="$PACKAGES openssh-server openssh-client"
PACKAGES="$PACKAGES netdata"

# 自定义叠加文件目录
FILES="files"

# 禁用 openssh-server 的 sshd 服务（默认由 dropbear 监听 22 端口）和 dockerd 服务（按需手动启动）
DISABLED_SERVICES="sshd dockerd"

make image PROFILE="$PROFILE" PACKAGES="$PACKAGES" FILES="$FILES" DISABLED_SERVICES="$DISABLED_SERVICES"

echo ""
echo "===== 固件生成完成，产物列表与体积 ====="
ls -lh bin/targets/x86/64/
