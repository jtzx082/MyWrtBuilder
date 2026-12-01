#!/bin/bash
set -euo pipefail

# 1. 预创建临时目录与 boot 目录，消除 TMPDIR 及 cp: cannot stat '.../root-x86/boot/.' 报错提醒
mkdir -p tmp
mkdir -p staging_dir/target-x86_64_musl/root-x86/boot

# 2. 伪装极简 OpenSSL/LibreSSL 配置文件
# 说明：ImageBuilder 自带的 openssl 为 LibreSSL，读取 Ubuntu 26.04 的 /etc/ssl/openssl.cnf 会因
# OpenSSL 3.5+ 语法不兼容报错，导致无法生成 local-private-key.pem 并引发后续 packages.adb 大量警告。
# 提供一个仅含注释的最小配置文件可彻底解决上述报错与警告。
printf '# Minimal OpenSSL/LibreSSL config for ImmortalWrt ImageBuilder\n' > "$PWD/tmp/openssl.cnf"
export OPENSSL_CONF="$PWD/tmp/openssl.cnf"

# 3. 宿主机临时路径伪装（Mock Stubs）
# 说明：cpulimit、openclash、passwall 的 init 脚本硬编码了 OpenWrt 绝对路径，在 Ubuntu 宿主机
# 离线执行 enable 时会输出 No such file or directory。在 CI 宿主机临时创建空占位文件可消除警告，
# 且不会进入目标固件镜像；脚本退出时通过 trap 自动清理，仅清理本次新建的文件与空目录。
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
# Diskman 磁盘管理
PACKAGES="$PACKAGES luci-i18n-diskman-zh-cn"
# CPU 占用限制
PACKAGES="$PACKAGES luci-i18n-cpulimit-zh-cn"
# collectd 统计
PACKAGES="$PACKAGES luci-i18n-statistics-zh-cn"

# 常用软件服务
# OpenClash 代理
PACKAGES="$PACKAGES luci-app-openclash"
# Passwall 代理
PACKAGES="$PACKAGES luci-i18n-passwall-zh-cn"
# frp 和 nps 内网穿透
PACKAGES="$PACKAGES luci-i18n-nps-zh-cn luci-i18n-frpc-zh-cn"

# 常用的网络存储组件
# 文件管理器（25.12 替代原 fileassistant）
PACKAGES="$PACKAGES luci-i18n-filemanager-zh-cn"
# 硬盘休眠
PACKAGES="$PACKAGES luci-i18n-hd-idle-zh-cn"
# p910nd 打印服务器
PACKAGES="$PACKAGES luci-i18n-p910nd-zh-cn"
# Samba 网络共享
PACKAGES="$PACKAGES luci-i18n-samba4-zh-cn"
# qBittorrent 下载器
PACKAGES="$PACKAGES luci-i18n-qbittorrent-zh-cn"
# Aria2 下载器
PACKAGES="$PACKAGES luci-i18n-aria2-zh-cn"
# FTP 服务器
PACKAGES="$PACKAGES luci-i18n-vsftpd-zh-cn"

# Docker 组件（仅保留 dockerman，避免与旧版 luci-app-docker 产生重复菜单与服务冲突）
PACKAGES="$PACKAGES luci-i18n-dockerman-zh-cn"

# VPN 类
# IPSec VPN
PACKAGES="$PACKAGES luci-i18n-ipsec-vpnd-zh-cn"
# Zerotier
PACKAGES="$PACKAGES luci-i18n-zerotier-zh-cn"

# 网络组件
# EQoS 网速控制
PACKAGES="$PACKAGES luci-i18n-eqos-zh-cn"
# 多线多拨与负载均衡
PACKAGES="$PACKAGES luci-app-syncdial luci-i18n-mwan3-zh-cn"
# 宽带监控 Nlbwmon
PACKAGES="$PACKAGES luci-i18n-nlbwmon-zh-cn"

# 界面翻译补全（25.12 已切换为 apk，软件包管理更名为 package-manager）
PACKAGES="$PACKAGES luci-i18n-package-manager-zh-cn luci-i18n-base-zh-cn luci-i18n-firewall-zh-cn"

# 内核打印驱动组件
PACKAGES="$PACKAGES kmod-usb-printer kmod-lp"

# 终端与运维工具
# zsh 终端
PACKAGES="$PACKAGES zsh"
# Vim 完整版，带语法高亮
PACKAGES="$PACKAGES vim-fuller"
# X/Y/ZMODEM 文件传输
PACKAGES="$PACKAGES lrzsz"
# OpenSSH
PACKAGES="$PACKAGES openssh-server openssh-client"
# Netdata 系统监控界面
PACKAGES="$PACKAGES netdata"

# 自定义叠加文件目录
FILES="files"

# 禁用 openssh-server 的 sshd 服务（默认由 dropbear 监听 22 端口）和 dockerd 服务（按需手动启动）
DISABLED_SERVICES="sshd dockerd"

make image PROFILE="$PROFILE" PACKAGES="$PACKAGES" FILES="$FILES" DISABLED_SERVICES="$DISABLED_SERVICES"

echo ""
echo "===== 固件生成完成，产物列表与体积 ====="
ls -lh bin/targets/x86/64/
