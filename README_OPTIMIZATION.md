# MyWrtBuilder (ImmortalWrt 25.12.2) 修复与优化说明

## 文件清单（解压后直接覆盖到仓库对应路径）

| 仓库路径 | 说明 |
| :--- | :--- |
| `.github/workflows/generate-x86_64.yml` | 优化后的 GitHub Actions 工作流（支持网页端勾选镜像格式、北京时间标签、日志降噪、Artifacts 保留 7 天、支持 `#` 注释过滤） |
| `build.sh` | 修复 OpenSSL 配置警告与 `boot/.` 报错提醒，移除重复的 `luci-i18n-docker-zh-cn`，末尾输出固件体积清单 |
| `scripts/builder-patch.sh` | 修复 `mkfs.fat` 小写卷标警告，支持按需开关 EXT4 / QCOW2 / VMDK / VDI / TARGZ，显著缩短编译时间与减小产物体积 |
| `external-package-urls.txt` | 保持为空文件（0 字节）；如需安装适配 25.12 的第三方 `.apk`，直接逐行填入下载链接即可（新工作流已支持 `#` 注释行） |

> **注意**：`scripts/clash.sh` 与 `scripts/zsh.sh` 当前运行正常，本次打包未包含这两个文件，请保留你仓库中原有的文件即可。

## 部署步骤

1. 解压本压缩包，将压缩包内的 4 个核心文件覆盖到 `jtzx082/MyWrtBuilder` 仓库的对应位置（注意保留隐藏目录 `.github/workflows/`）。
2. 提交并推送到 `main` 分支。
3. 在 GitHub 仓库的 **Actions** -> **Build ImmortalWrt x86_64** 页面点击 **Run workflow**，按需勾选 `build_ext4`、`build_qcow2`、`build_vmdk`、`build_vdi` 后触发构建。
