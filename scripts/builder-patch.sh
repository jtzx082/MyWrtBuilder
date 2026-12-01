#!/bin/bash
set -euo pipefail

echo "Start Builder Patch !"
echo "Current Path: $PWD"

CONFIG_FILE=".config"

# 通用 .config 修改函数：存在则替换，不存在则追加
set_config() {
  local key="$1"
  local val="$2"
  if grep -qE "^(# )?${key}(=| is not set)" "$CONFIG_FILE"; then
    if [ "$val" = "n" ]; then
      sed -i -E "s~^(# )?${key}(=.*| is not set)$~# ${key} is not set~" "$CONFIG_FILE"
    else
      sed -i -E "s~^(# )?${key}(=.*| is not set)$~${key}=${val}~" "$CONFIG_FILE"
    fi
  else
    if [ "$val" = "n" ]; then
      echo "# ${key} is not set" >> "$CONFIG_FILE"
    else
      echo "${key}=${val}" >> "$CONFIG_FILE"
    fi
  fi
}

# 将布尔值/开关统一转为 y 或 n
to_yn() {
  case "${1:-n}" in
    y|Y|yes|YES|true|TRUE|1) echo "y" ;;
    *) echo "n" ;;
  esac
}

# 1. 分区大小配置（支持由工作流环境变量覆盖）
set_config "CONFIG_TARGET_KERNEL_PARTSIZE" "${KERNEL_PARTSIZE:-32}"
set_config "CONFIG_TARGET_ROOTFS_PARTSIZE" "${ROOTFS_PARTSIZE:-1024}"

# 2. 镜像格式按需开关（默认仅保留 squashfs，显著缩短编译耗时与减小产物体积）
set_config "CONFIG_TARGET_ROOTFS_SQUASHFS" "y"
set_config "CONFIG_TARGET_ROOTFS_EXT4FS" "$(to_yn "${BUILD_EXT4:-n}")"
set_config "CONFIG_TARGET_ROOTFS_TARGZ" "$(to_yn "${BUILD_TARGZ:-n}")"
set_config "CONFIG_ISO_IMAGES" "n"
set_config "CONFIG_QCOW2_IMAGES" "$(to_yn "${BUILD_QCOW2:-n}")"
set_config "CONFIG_VMDK_IMAGES" "$(to_yn "${BUILD_VMDK:-n}")"
set_config "CONFIG_VDI_IMAGES" "$(to_yn "${BUILD_VDI:-n}")"
set_config "CONFIG_VHDX_IMAGES" "$(to_yn "${BUILD_VHDX:-n}")"

# 3. 修复 mkfs.fat 小写卷标警告 (mkfs.fat: Warning: lowercase labels might not work properly)
if [ -f scripts/gen_image_generic.sh ]; then
  sed -i 's/-n kernel/-n KERNEL/g' scripts/gen_image_generic.sh
fi

# 4. 预创建 boot 目录，防止 x86 打包阶段反复输出 cp: cannot stat '.../root-x86/boot/.'
mkdir -p staging_dir/target-x86_64_musl/root-x86/boot

echo "Builder Patch Applied:"
grep -E "^(# )?(CONFIG_TARGET_KERNEL_PARTSIZE|CONFIG_TARGET_ROOTFS_PARTSIZE|CONFIG_TARGET_ROOTFS_SQUASHFS|CONFIG_TARGET_ROOTFS_EXT4FS|CONFIG_TARGET_ROOTFS_TARGZ|CONFIG_ISO_IMAGES|CONFIG_QCOW2_IMAGES|CONFIG_VMDK_IMAGES|CONFIG_VDI_IMAGES|CONFIG_VHDX_IMAGES)" "$CONFIG_FILE" || true
