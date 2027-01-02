<div align="center">

# OpenWrt HelloWorld

**整份清单，6 个 SDK 目标，一个带签名的软件源——全部由源码重新编译，没有一个是手工上传的二进制。**

[![Build Packages](https://github.com/MinimaxFlora/openwrt_helloworld/actions/workflows/build-packages.yml/badge.svg?branch=master)](https://github.com/MinimaxFlora/openwrt_helloworld/actions/workflows/build-packages.yml)
![OpenWrt](https://img.shields.io/badge/OpenWrt-24.10%20%7C%2025.12-00A0E9?style=flat-square)
![Arch](https://img.shields.io/badge/arch-x86__64%20%7C%20aarch64-4B8BBE?style=flat-square)
![Feed](https://img.shields.io/badge/feed-usign%20%2B%20apk%20signed-success?style=flat-square)

[软件源](https://opkg.tatalvpai.vip/)

简体中文 · [繁體中文](README_zh_TW.md) · [English](README_en.md) · [日本語](README_ja.md) · [한국어](README_ko.md)

</div>

---

## ✨ 这个源是什么

`openwrt_helloworld` 是一个为 **OpenWrt / ImmortalWrt** 维护的软件源，只收录路由器上真正会跑的东西：
eBPF 透明代理内核（`dae`、`honk`）、围绕它们构建的 LuCI 前端，以及一整套代理引擎、DNS 工具和透明路由组件。

这个源里**没有任何一个二进制是手工打包上传的**。每一个 `.ipk` / `.apk` 都由仓库里这份公开的 GitHub Actions
工作流产出：在**官方 OpenWrt SDK 容器**里按目标架构、目标发行版编译，在 runner 上**签名**，再通过 **HTTPS** 分发。

- **每个目标都是整份清单**——下面目录里的 **70 个组件**，加上各插件自带语言的 LuCI 翻译包——覆盖 **3 种架构 × 2 个 OpenWrt 版本**。
- **构建过程全程可见**——工作流就是唯一的构建系统，可以读、可以 fork、可以自己重跑。
- **索引与包均签名**——24.10 用 `usign`，25.12 用 `apk` adb 签名。路由器上不需要 `--allow-untrusted`。

## 📦 软件包清单

### ⚙️ 代理内核

| 软件包 | 说明 |
| :--- | :--- |
| `dae` | eBPF 透明代理内核，kdae 分支（`olicesx/dae`），带原生 API，安装为 `/usr/bin/dae` |
| `honk` | `daeuniverse/honk` 的 eBPF 透明代理内核，兼容 dae 配置语法，安装为 `/usr/bin/honk-core` |
| `mihomo` | Mihomo（Clash.Meta）内核 |
| `sing-box` · `sing-box-tiny` | 通用代理平台，完整版与体积优化版 |
| `xray-core` | Xray-core |
| `hysteria` | Hysteria 2（v2.14.x） |
| `naiveproxy` | 基于 Chromium 网络栈的 naive 客户端 |
| `tuic-client` | TUIC v5 客户端 |
| `shadow-tls` | ShadowTLS v3 |
| `v2ray-plugin` · `xray-plugin` | Shadowsocks 的 SIP003 传输插件 |
| `momo` | 基于 sing-box 的透明代理守护进程，自带 UCI 配置 |
| `nikki` | 基于 Mihomo 的透明代理守护进程，自带 UCI 配置 |

### 🖥️ LuCI 插件

| 软件包 | 面板 |
| :--- | :--- |
| `luci-app-daeuniverse` | DAE Universe——用一套界面同时管理 `honk` 与 `dae`，内置 Doona 面板 |
| `luci-app-nikki` | Nikki（Mihomo） |
| `luci-app-momo` | Momo（sing-box） |
| `luci-app-homeproxy` | HomeProxy——Sing-Box/TUN 代理平台 |
| `luci-app-openclash` | OpenClash |
| `luci-app-passwall` · `luci-app-passwall2` | PassWall 1 / 2 |
| `luci-app-ssr-plus` | SSR Plus+ |
| `luci-app-fchomo` | FullCombo Shark!——Mihomo 的灵活定制面板 |

每个面板还会产出各自的 `luci-i18n-*` 翻译包（`zh-cn`、`zh-tw`、`ru`、`fa` 等），由 `luci.mk` 从各应用的 `.po` 文件直接生成。

### 🔀 Shadowsocks 系列

`shadowsocks-rust-{sslocal,ssserver,ssmanager,ssservice,ssurl}` ·
`shadowsocks-libev-{ss-local,ss-redir,ss-server,ss-tunnel,config,ss-rules}` ·
`shadowsocksr-libev-ssr-{check,local,nat,redir,server}` ·
`simple-obfs-{client,server}`

### 🌐 DNS、透明路由与工具

`chinadns-ng` · `dns2socks` · `dns2socks-rust` · `dns2tcp` · `ipt2socks` · `redsocks2` · `microsocks` ·
`tcping` · `geoview` · `v2ray-geoip` · `v2ray-geosite` ·
`3proxy` 及其 `3proxy-lib-{pam,pcre,ssl,strings,traffic,transparent}` 插件与
`3proxy-mod-{ftppr,mycrypt,pop3p,proxy,smtpp,socks,tcppm,tlspr,udppm}` 模块 · `lua-neturl`

## 🚀 安装

> [!WARNING]
> 安装前请先**导入签名公钥**（24.10 用 `key-build.pub`，25.12 用 `key-build.pem`），并按**当前架构与 OpenWrt 版本**选对源地址。**不要混用 24.10 与 25.12 的源**——两者的包格式与签名方式不同。

### OpenWrt 24.10 — opkg

```sh
# 1. 导入源公钥
wget -O /tmp/key-build.pub https://opkg.tatalvpai.vip/key-build.pub
opkg-key add /tmp/key-build.pub

# 2. 按当前架构添加源
echo "src/gz helloworld https://opkg.tatalvpai.vip/openwrt-24.10/$(. /etc/openwrt_release ; echo $DISTRIB_ARCH)" \
  >> /etc/opkg/customfeeds.conf

# 3. 刷新并安装
opkg update
opkg install luci-app-daeuniverse honk
```

### OpenWrt 25.12 — apk

```sh
# 1. 导入源公钥
wget -O /etc/apk/keys/key-build.pem https://opkg.tatalvpai.vip/key-build.pem

# 2. 按当前架构添加源
echo "https://opkg.tatalvpai.vip/openwrt-25.12/$(cat /etc/apk/arch)/packages.adb" \
  >> /etc/apk/repositories.d/customfeeds.list

# 3. 刷新并安装
apk update
apk add luci-app-daeuniverse honk
```

两套源分别用 `.github/keys/` 里的密钥签名。装完 LuCI 插件**建议重启一次**，让新菜单项加载出来。

## 🧬 eBPF 内核需要内核 BTF

`dae` 与 `honk` 都是 **CO-RE eBPF** 程序，运行时需要当前内核的 **BTF** 信息，来源二选一：

- `/sys/kernel/btf/vmlinux`——固件内核开启 `CONFIG_KERNEL_DEBUG_INFO_BTF=y` 时自带；或
- 安装 `vmlinux-btf` 包，与内核一起装上。

希望不额外装包就能跑这两个内核的固件，请在编译时打开：

```
CONFIG_KERNEL_CGROUP_BPF=y
CONFIG_KERNEL_BPF_EVENTS=y
CONFIG_KERNEL_KPROBES=y
CONFIG_KERNEL_KPROBE_EVENTS=y
CONFIG_KERNEL_DEBUG_INFO_BTF=y
```

`honk` 额外需要 `kmod-nft-queue`，`dae` 不需要。两者都依赖 `kmod-sched-core`、`kmod-sched-bpf`、
`kmod-veth`、`v2ray-geoip`、`v2ray-geosite` 与 `ca-bundle`，这些会**随包自动安装**。

## 🛠️ 编译进自己的固件

```sh
# 1. 移除 openwrt feeds 里会与本源冲突的包
rm -rf feeds/packages/net/{xray-core,v2ray-core,v2ray-geodata,sing-box}

# 2. 把本仓库作为包目录加入
git clone https://github.com/MinimaxFlora/openwrt_helloworld package/helloworld

# 3. 使用 1.27.x 的 Go（与本源内核的构建版本一致）
rm -rf feeds/packages/lang/golang
git clone https://github.com/sbwml/packages_lang_golang -b 27.x feeds/packages/lang/golang
```

然后 `make menuconfig`，在 **Network → Web Servers/Proxies** 下勾选需要的包即可。只想打包其中一个内核时，
在 `luci-app-daeuniverse` 里取消 `DAEU_WITH_HONK` 或 `DAEU_WITH_DAE`。

## 🏭 这个源是怎么产出的

```
Actions → Build Packages → Run workflow
```

每次运行**三个 job**：

**`cores`**——2 个目标（`x86_64`、`aarch64_generic`）。`dae` 和 `honk` 属于“二进制外壳包”：Makefile
只负责把 `dae/files/dae.bin`、`honk/files/honk-core.bin` 装进 ipk，而生成这两个文件的脚本需要一整套宿主
工具链，OpenWrt SDK 容器里恰恰没有。所以先由 runner 把它们编出来，校验是目标架构的**静态 ELF**，再交给打包 job。

| 工具 | 用途 | 版本 |
| :--- | :--- | :--- |
| Go | `dae` 编译与 `bpf2go` | 1.27.x（`GOTOOLCHAIN=auto` 跟随 `go.mod`） |
| clang / llvm-strip | 生成 eBPF 对象、bindgen | 发行版自带 LLVM |
| rustup stable + nightly | `honk-core` / `crates/honk-ebpf` | 取自 honk 自己的 `rust-toolchain.toml` |
| zig | `honk-core` 的 musl 交叉链接 | `0.17.1`（工作流输入可改） |
| cargo-zigbuild | musl 目标驱动 | 最新 |
| bpf-linker | aya eBPF 链接器 | `0.11.0` |

**`build`**——6 个组合：`x86_64`、`aarch64_generic`、`aarch64_cortex-a53` × `openwrt-24.10`、
`openwrt-25.12`。每个 job 克隆本仓库、注入对应架构的内核二进制，以 `ARCH=<架构>-<版本>` 调用
`sbwml/openwrt-gh-action-sdk`，最后**强制断言** `dae`、`honk`、`luci-app-daeuniverse` 确实产出了包——
内核被静默跳过会直接让这次运行失败，而不是发布一个缺件的源。

**`publish`**——重建并签名全部索引，然后把一个全新的单次提交**强推**到 `opkg` 分支：

- 24.10：`ipkg-make-index.sh` → `Packages` → `gzip` → `usign -S` → `Packages.sig`
- 25.12：对每个 `.apk` 执行 `apk adbsign`（CI 构建密钥是一次性的，必须用源私钥重签）→
  `apk mkndx --sign-key` 生成 `packages.adb`，同时生成 `index.json`

### 🗂️ 发布后的目录结构（`opkg` 分支 = 站点根目录）

```
opkg
├── openwrt-24.10/
│   ├── aarch64_cortex-a53/    # *.ipk + Packages / Packages.gz / Packages.sig
│   ├── aarch64_generic/
│   └── x86_64/
├── openwrt-25.12/
│   └── <arch>/                # *.apk + packages.adb / index.json
├── key-build.pub              # usign 公钥（24.10）
├── key-build.pem              # EC P-256 公钥（25.12）
├── CNAME · .nojekyll
└── index.html                 # Caddy 风格的目录浏览页
```

## 🔐 仓库 Secrets 与 Pages 配置

| Secret | 用途 |
| :--- | :--- |
| `OPKG_PRIVATE_KEY` | usign 私钥（`key-build.sec`），签 24.10 索引 |
| `APK_PRIVATE_KEY` | EC P-256 私钥（PEM），签 25.12 的包与索引 |

Pages：源分支 `opkg`、目录 `/`；自定义域名 `opkg.tatalvpai.vip`；DNS 是到 `minimaxflora.github.io` 的
CNAME，**必须关闭 Cloudflare 代理（灰云）**，否则 GitHub 无法签发证书。GitHub Pages 没有目录浏览，所以
发布时用 `.github/pages/make_index.py` 为根目录和每个 `版本/架构` 目录重新生成 `index.html`。

> 6 个组合的产物合计约 **1 GB**，已经接近 GitHub Pages 的实际上限。如果继续增长，可以裁剪矩阵或把源迁到自己的
> 对象存储——除此之外不需要改动任何东西。

## 🙏 致谢

这里的每个包都来自上游项目：OpenWrt、ImmortalWrt、daeuniverse、sbwml、QiuSimons、Xray、SagerNet、
MetaCubeX 以及许多其他贡献者。本仓库提供的是**打包方式、交叉编译流程与分发管线**。每个包保留其上游许可证，
源元数据本身不另行声明许可证。
