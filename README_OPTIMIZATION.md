# MyWrtBuilder (ImmortalWrt 25.12.2) 修复与优化说明 (v4)

## v4 关键修复

- **修复 `combined-efi` 镜像开机报 `error: unknown filesystem.`**：
  - 原因：v1~v3 版 `scripts/builder-patch.sh` 为消除 `mkfs.fat` 小写卷标提示，将启动分区卷标 `-n kernel` 改成了大写 `-n KERNEL`。但 ImmortalWrt `combined-efi` 的 `/boot/grub/grub.cfg` 依赖区分大小写的 `search -l kernel -s root` 来定位启动分区，导致 `$root` 匹配失败。
  - 修复：移除 `scripts/builder-patch.sh` 中的 `sed -i 's/-n kernel/-n KERNEL/g'`，恢复官方默认小写卷标 `kernel`（编译日志里 `mkfs.fat` 的 lowercase warning 完全无害，可忽略）。

## 文件清单（解压后直接覆盖到仓库对应路径）

| 仓库路径 | 说明 |
| :--- | :--- |
| `scripts/builder-patch.sh` | **本次修复的核心文件**（恢复官方小写 `kernel` 启动分区卷标） |
| `.github/workflows/generate-x86_64.yml` | GitHub Actions 工作流（含 LAN IP、WAN/LAN 口、root 密码、分区大小与镜像格式设置项） |
| `scripts/custom-init.sh` | 校验网络参数、生成 SHA-256 密码哈希与 `files/etc/uci-defaults/99-zzz-custom-init` |
| `build.sh` | 固件装包、OpenSSL 伪装与宿主机占位脚本 |
| `external-package-urls.txt` | 空白文件（0 字节，按需添加 `.apk` 链接） |

> 仓库原有的 `scripts/clash.sh` 与 `scripts/zsh.sh` 请保留，无需替换。
