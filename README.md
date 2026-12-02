<div align="center">

  <h1>🚀 OpenWrt HelloWorld</h1>
  <p><b>专为 OpenWrt / ImmortalWrt 打造的纯净、高频同步插件集合仓库</b></p>
  <p><a href="https://opkg.tatalvpai.vip/">opkg.tatalvpai.vip</a> · 由 GitHub Actions 编译、签名并发布</p>

</div>

---

### 📦 仓库简介

**`openwrt_helloworld`** 聚合了网络增强与科学上网相关的核心插件及依赖，定期紧跟上游源码更新，确保编译兼容性与稳定性。

| 插件名称 | 组件目录 | 核心功能说明 |
| :--- | :--- | :--- |
| **SSR Plus+** | `luci-app-ssr-plus` | 经典多协议代理客户端，支持主流节点订阅与分流 |
| **PassWall** | `luci-app-passwall` | 界面直观、规则灵活的代理与分流工具 |
| **PassWall 2** | `luci-app-passwall2` | 基于 Xray/Sing-box 架构重构的新一代代理插件 |
| **OpenClash** | `luci-app-openclash` | 适配 Clash / Mihomo 内核的全功能可视化代理客户端 |
| **HomeProxy** | `luci-app-homeproxy` | 专为 ImmortalWrt / OpenWrt 设计的现代 Sing-box 客户端 |
| **核心依赖库** | `xray-core` / `sing-box` / `mihomo` 等 | 完整配套的二进制内核与加密/分流依赖组件 |

---

### 🛠️ 编译进固件

```shell
# 移除 openwrt feeds 自带的核心包
rm -rf feeds/packages/net/{xray-core,v2ray-core,v2ray-geodata,sing-box}
git clone https://github.com/MinimaxFlora/openwrt_helloworld package/helloworld

# 更新 golang 1.27 版本
rm -rf feeds/packages/lang/golang
git clone https://github.com/sbwml/packages_lang_golang -b 27.x feeds/packages/lang/golang
```

---

### 📥 在线软件源（opkg / apk）

编译产物会自动上传到 `https://opkg.tatalvpai.vip/`，可以直接在路由器上添加软件源。

#### OpenWrt 24.10（opkg）

```shell
# 1. 导入签名公钥
wget -O /tmp/key-build.pub https://opkg.tatalvpai.vip/key-build.pub
opkg-key add /tmp/key-build.pub

# 2. 添加软件源
echo "src/gz helloworld https://opkg.tatalvpai.vip/openwrt-24.10/$(. /etc/openwrt_release ; echo $DISTRIB_ARCH)" >> /etc/opkg/customfeeds.conf

# 3. 更新索引
opkg update
```

#### OpenWrt 25.12（apk）

```shell
# 1. 导入签名公钥
wget -O /etc/apk/keys/key-build.pem https://opkg.tatalvpai.vip/key-build.pem

# 2. 添加软件源
echo "https://opkg.tatalvpai.vip/openwrt-25.12/$(cat /etc/apk/arch)/packages.adb" >> /etc/apk/repositories.d/customfeeds.list

# 3. 更新索引
apk update
```

> 安装完成后建议重启一次路由器，让新装的 LuCI 插件生效。

---

### 🔄 构建与发布流程

`.github/workflows/build-packages.yml` 对每个 `架构 × 版本` 组合跑一个 job：

1. `actions/checkout` 只取出 `.github/`（sparse checkout 到 `ci/`），供后续部署脚本使用；
2. `sbwml/actions@free-disk` 清理磁盘；
3. 克隆 feed（本仓库 + `luci-app-mosdns` + `feeds_packages_lang_node-prebuilt`）；
4. `sbwml/openwrt-gh-action-sdk@helloworld` 用 SDK 编译 `PACKAGES` 列出的包（`ARCH` 传 `架构-SDK标签`，如 `x86_64-openwrt-24.10`，用来选择 OpenWrt 版本）；
5. `ci/.github/scripts/deploy.sh upload` 把 `bin/packages/<arch>/packages_ci/` 通过 SSH 打包上传到服务器；
6. `ci/.github/scripts/deploy.sh sign opkg|apk` 在服务器上重建并签名索引。

服务器目录结构：

```
/var/www/opkg/
├── key-build.pub                     # usign 公钥（24.10 / opkg）
├── key-build.pem                     # EC P-256 公钥（25.12 / apk）
├── openwrt-24.10/<arch>/             # *.ipk + Packages / Packages.gz / Packages.sig
└── openwrt-25.12/<arch>/             # *.apk + packages.adb / index.json
```

签名工具与脚本（仅在服务器上，仓库不保存私钥）：

```
/opt/tools/{apk,usign,mkhash,ipkg-make-index.sh}
/opt/sbin/opkg-sign <tag> <arch>      # 24.10：ipkg-make-index + gzip + usign -S
/opt/sbin/apk-sign  <tag> <arch>      # 25.12：apk adbsign 重签包 + apk mkndx 签名索引
/opt/opkg-keys/                       # 私钥，权限 600，不在 Web 目录内
```

#### 需要的仓库 Secrets
| Secret | 必填 | 说明 |
| :--- | :--- | :--- |
| `VPS_SSH_KEY` | 二选一 | 部署用私钥（ed25519），公钥需加入服务器 `~/.ssh/authorized_keys` |
| `VPS_PASSWORD` | 二选一 | root 密码，未配置 `VPS_SSH_KEY` 时使用（需要 `sshpass`，runner 会自动装） |
| `VPS_HOST` | 否 | 服务器地址，默认 `103.116.247.139` |
| `VPS_PORT` | 否 | SSH 端口，默认 `22` |
| `VPS_USER` | 否 | 登录用户，默认 `root` |

> 推荐使用 `VPS_SSH_KEY`：私钥只存在于 GitHub Secret 中，服务器上关闭密码登录也不会影响发布。

#### 服务器初始化（一次性）

服务器上的签名环境由仓库里的 `.github/server/` 提供，换机器或重装系统后可以直接重建：

```shell
# 在本机执行：把脚本和签名工具传到服务器
scp -r .github/server .github/tools root@103.116.247.139:/root/opkg-server-setup

# 在服务器上执行：生成密钥、安装脚本、配置 Caddy（可重复执行，已有密钥不会被覆盖）
ssh root@103.116.247.139 'bash /root/opkg-server-setup/install.sh'

# 生成部署密钥，并授权给服务器（deploy_key 的内容填进仓库 Secret VPS_SSH_KEY）
ssh-keygen -t ed25519 -N '' -C openwrt-helloworld-deploy -f deploy_key
ssh root@103.116.247.139 'cat >> /root/.ssh/authorized_keys' < deploy_key.pub
```

`install.sh` 会完成：安装 `/opt/tools/*` → 生成 `/opt/opkg-keys/` 密钥对（usign + EC P-256，权限 600）→ 只把公钥发布到 `/var/www/opkg/key-build.{pub,pem}` → 安装 `/opt/sbin/{opkg-sign,apk-sign}` → 校验并加载 `Caddyfile`。

> 私钥永远不会进入 Web 目录，也不会进入仓库；泄露或轮换密钥时删除 `/opt/opkg-keys/` 下对应文件后重跑 `install.sh` 即可，但要同时更新 README 里给用户复制的公钥链接说明。

#### 发布行为

- 每次发布会**清空**目标 `openwrt-<版本>/<架构>/` 目录再上传（与上游 `opkg.cooluc.com` 的行为一致），因此某个包编译失败时该架构的旧包也会被移除；如需保留旧包，去掉 `deploy.sh` 中的 `find ... -delete`。
- 默认每天 UTC 16:00（北京时间 00:00）自动构建；不需要可以删掉 `on.schedule` 或注释掉。
- 手动触发：Actions → Build Packages → Run workflow。
