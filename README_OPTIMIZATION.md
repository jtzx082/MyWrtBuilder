# MyWrtBuilder (ImmortalWrt 25.12.2) 修复与优化说明 (v3)

## v3 新增功能（Actions 网页端直接配置）

1. **自定义默认 LAN 管理 IP (`lan_ip`)**
   - 默认 `192.168.1.1`，可改为 `192.168.5.1`、`10.0.0.1` 等任意合法 IPv4，构建前自动校验格式。
2. **四网口软路由默认 WAN / LAN 口指定 (`wan_if`、`lan_ifs`)**
   - 适配 ImmortalWrt 25.12 `br-lan` (`config device`) 桥接配置。
   - **常用四网口写法 1（自动分配其余网口）**：`wan_if` 填 `eth0`（或 `eth3`），`lan_ifs` 留空 -> 开机自动将除 WAN 外的其余所有物理网口加入 `br-lan`。
   - **常用四网口写法 2（精确指定）**：`wan_if` 填 `eth0`，`lan_ifs` 填 `eth1 eth2 eth3`（支持空格或逗号分隔），构建前自动检查 WAN/LAN 是否冲突。
   - **旁路由 / 全 LAN 模式**：`wan_if` 填 `none`，`lan_ifs` 留空（或填 `eth0 eth1 eth2 eth3`）-> 自动移除 WAN/WAN6 并将全部网口划入 `br-lan`。
   - **保持系统默认**：两项均留空。
3. **可选默认 root 密码 (`root_password`)**
   - 默认留空（无密码），留空时不会改动 `/etc/shadow`。
   - 构建时在 Ubuntu Runner 上通过 `openssl passwd -5` 生成 SHA-256 哈希写入 `/etc/uci-defaults/99-zzz-custom-init`，固件内不保存明文密码。
   - **公开仓库安全模式**：在仓库 `Settings -> Secrets and variables -> Actions` 新增 `ROOT_PASSWORD`，触发构建时在 `root_password` 框填 `@SECRET` 即可避免明文出现在 Actions 页面。

## 文件清单（解压后直接覆盖到仓库对应路径）

| 仓库路径 | 说明 |
| :--- | :--- |
| `.github/workflows/generate-x86_64.yml` | GitHub Actions 工作流（含 LAN IP、WAN/LAN 口、root 密码、分区大小与镜像格式设置项） |
| `scripts/custom-init.sh` | 新增：校验网络参数、生成 SHA-256 密码哈希与 `files/etc/uci-defaults/99-zzz-custom-init` |
| `scripts/builder-patch.sh` | `.config` 分区大小与镜像格式补丁 |
| `build.sh` | 固件装包、OpenSSL 伪装与宿主机占位脚本 |
| `external-package-urls.txt` | 空白文件（0 字节，按需添加 `.apk` 链接） |

> 仓库原有的 `scripts/clash.sh` 与 `scripts/zsh.sh` 请保留，无需替换。
