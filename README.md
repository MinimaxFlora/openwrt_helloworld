<div align="center">

  <h1>🚀 OpenWrt HelloWorld</h1>
  <p><b>专为 OpenWrt / ImmortalWrt 打造的纯净、高频同步插件集合仓库</b></p>
  <p><a href="https://opkg.tatalvpai.vip/">opkg.tatalvpai.vip</a> · GitHub Actions 编译 → 签名 → 发布到 <code>opkg</code> 分支 → GitHub Pages</p>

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

编译产物发布在 `opkg` 分支，由 GitHub Pages 提供 <https://opkg.tatalvpai.vip/>。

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

```
Actions → Build Packages → Run workflow
```

1. **build**（6 个 job：3 架构 × 2 版本）：`sbwml/openwrt-gh-action-sdk` 用对应版本的 SDK 容器编译，`ARCH` 传 `架构-openwrt版本`（如 `x86_64-openwrt-24.10`）；产物作为 artifact 上传。
2. **publish**：下载全部 artifact → 在 runner 上重建并签名索引 → 生成 `opkg` 分支的完整目录树 → 强制推送到 `opkg` 分支（每次一个全新 commit，分支不会累积历史）→ GitHub Pages 自动部署。

发布后的分支结构（= 站点根目录，和 `opkg.cooluc.com` 一致）：

```
opkg 分支
├── openwrt-24.10/
│   ├── aarch64_cortex-a53/   # *.ipk + Packages / Packages.gz / Packages.sig
│   ├── aarch64_generic/
│   └── x86_64/
├── openwrt-25.12/
│   └── <arch>/               # *.apk + packages.adb / index.json
├── key-build.pub             # usign 公钥（24.10 / opkg）
├── key-build.pem             # EC P-256 公钥（25.12 / apk）
├── CNAME
└── .nojekyll
```

签名方式：

- **24.10**：`ipkg-make-index.sh` 生成 `Packages` → `gzip` → `usign -S` 生成 `Packages.sig`；
- **25.12**：`apk adbsign` 用固定的 feed 私钥重签每个 `.apk`（CI 构建密钥是一次性的，不重签客户端会验签失败）→ `apk mkndx --sign-key` 生成签名索引 `packages.adb`，同时生成 `index.json`。

#### 需要的仓库 Secrets

| Secret | 说明 |
| :--- | :--- |
| `OPKG_PRIVATE_KEY` | usign 私钥（`key-build.sec` 内容），签 24.10 索引 |
| `APK_PRIVATE_KEY` | EC P-256 私钥（PEM），签 25.12 的包和索引 |

对应公钥已随仓库放在 `.github/keys/`，每次发布复制到站点根目录，供客户端导入。

#### Pages 配置

- Pages 源：分支 `opkg`，目录 `/`；
- 自定义域名：`opkg.tatalvpai.vip`（`opkg` 分支里的 `CNAME`）；
- DNS：Cloudflare 上 `opkg` 记录为 `CNAME → minimaxflora.github.io`，**必须关闭代理（灰云）**，否则 GitHub 无法签发证书；
- GitHub Pages 没有目录浏览，所以发布时会用 `.github/pages/make_index.py` 为根目录和每个 `版本/架构` 目录生成 `index.html`；样式照抄 Caddy 文件服务器的 `browse.html`（`browse.css` / `browse.js` 取自 caddy 源码，Apache-2.0），只是把排序/分页这些需要服务端渲染的部分换成浏览器端的列表/网格切换和搜索。
- 根目录页面底部按 `opkg.cooluc.com` 的样式列出了 25.12 / 24.10 两个源的接入步骤（中文），站点图标是 `.github/pages/favicon.ico`。

> 注意：GitHub Pages 站点建议不超过 1 GB，本项目 6 个组合的二进制合计约 1 GB 左右，接近上限；如果超限，可以删减矩阵或改回自有服务器托管。
