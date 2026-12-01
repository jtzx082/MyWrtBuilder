# MyWrtBuilder (ImmortalWrt 25.12.2) 修复与优化说明 (v2)

## 本次修复与伪装优化内容

1. **修复本地签名密钥生成失败与 100+ 行 `packages.adb` 警告** (`build.sh`)
   - 原因：Ubuntu 26.04 的 `/etc/ssl/openssl.cnf` 使用了 OpenSSL 3.5+ 语法，ImageBuilder 内置的 LibreSSL 解析失败，导致 `local-private-key.pem` 未生成，`apk` 无法构建本地索引 `packages.adb`。
   - 修复：生成仅含注释的极简配置文件 `$PWD/tmp/openssl.cnf` 并导出为 `OPENSSL_CONF`，既消除原路径缺失警告，又确保本地签名密钥与 `packages.adb` 索引正常生成。

2. **通过宿主机临时占位（伪装）消除第三方插件离线启用报错** (`build.sh`)
   - 在 CI 宿主机临时创建 `/lib/functions.sh`、`/lib/functions/network.sh`、`/usr/share/openclash/log.sh`、`/usr/share/openclash/openclash_etag.sh` 空占位文件，消除 `cpulimit`、`openclash`、`passwall` 离线 `enable` 时的 12 行 `No such file or directory` 提醒。
   - 占位文件仅位于 Ubuntu 宿主机，不会进入固件镜像，脚本退出时通过 `trap` 自动清理。

3. **新增 `VHDX` 镜像开关** (`generate-x86_64.yml`、`scripts/builder-patch.sh`)
   - 补齐 25.12 默认开启的 `CONFIG_VHDX_IMAGES` 开关（默认关闭），默认构建产物总体积可从 `1.1 GiB` 进一步压缩至约 `630 MiB`。

4. **默认配置与日志降噪** (`generate-x86_64.yml`)
   - `rootfs_size` 默认调整为 `1024`（MiB），`build_qcow2` 默认关闭，均可在 Actions 页面一键调整。
   - 使用 `NEEDRESTART_SUSPEND=1` 彻底屏蔽 `apt-get` 末尾的 `Service restarts being deferred` 提示。

## 文件清单（解压后覆盖到仓库对应路径）

| 仓库路径 | 说明 |
| :--- | :--- |
| `.github/workflows/generate-x86_64.yml` | GitHub Actions 工作流配置 |
| `build.sh` | 固件装包、极简 OpenSSL 伪装、宿主机临时占位伪装与镜像生成脚本 |
| `scripts/builder-patch.sh` | `.config` 分区大小与镜像格式补丁（含 `VHDX` 开关） |
| `external-package-urls.txt` | 空白文件（0 字节，按需添加 `.apk` 链接，支持 `#` 注释） |

> 仓库原有的 `scripts/clash.sh` 与 `scripts/zsh.sh` 运行正常，请保留无需替换。
