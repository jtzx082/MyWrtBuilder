#!/bin/bash
set -euo pipefail

# 修复 ImageBuilder 自带 openssl 找不到硬编码配置路径的警告
if [ -f /etc/ssl/openssl.cnf ]; then
  export OPENSSL_CONF=/etc/ssl/openssl.cnf
fi

# 预创建临时目录与 boot 目录，消除 TMPDIR 及 cp: cannot stat '.../root-x86/boot/.' 报错提醒
mkdir -p tmp
mkdir -p staging_dir/target-x86_64_musl/root-x86/boot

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
