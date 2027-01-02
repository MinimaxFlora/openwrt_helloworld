<div align="center">

# OpenWrt HelloWorld

**整份清單，6 個 SDK 目標，一個帶簽章的軟體源——全部由原始碼重新編譯，沒有一個是手工上傳的二進位檔。**

[![Build Packages](https://github.com/MinimaxFlora/openwrt_helloworld/actions/workflows/build-packages.yml/badge.svg?branch=master)](https://github.com/MinimaxFlora/openwrt_helloworld/actions/workflows/build-packages.yml)
![OpenWrt](https://img.shields.io/badge/OpenWrt-24.10%20%7C%2025.12-00A0E9?style=flat-square)
![Arch](https://img.shields.io/badge/arch-x86__64%20%7C%20aarch64-4B8BBE?style=flat-square)
![Feed](https://img.shields.io/badge/feed-usign%20%2B%20apk%20signed-success?style=flat-square)

[軟體源](https://opkg.tatalvpai.vip/)

[简体中文](README.md) · 繁體中文 · [English](README_en.md) · [日本語](README_ja.md) · [한국어](README_ko.md)

</div>

---

## ✨ 這個源是什麼

`openwrt_helloworld` 是一個為 **OpenWrt / ImmortalWrt** 維護的軟體源，只收錄路由器上真正會跑的東西：
eBPF 透明代理核心（`dae`、`honk`）、圍繞它們建構的 LuCI 前端，以及一整套代理引擎、DNS 工具與透明路由元件。

這個源裡**沒有任何一個二進位檔是手工打包上傳的**。每一個 `.ipk` / `.apk` 都由倉庫裡這份公開的 GitHub Actions
工作流程產出：在**官方 OpenWrt SDK 容器**裡按目標架構、目標發行版編譯，在 runner 上**簽章**，再透過 **HTTPS** 分發。

- **每個目標都是整份清單**——下面目錄裡的 **70 個元件**，加上各外掛自帶語言的 LuCI 翻譯包——涵蓋 **3 種架構 × 2 個 OpenWrt 版本**。
- **建置過程全程可見**——工作流程就是唯一的建置系統，可以讀、可以 fork、可以自己重跑。
- **索引與套件均簽章**——24.10 用 `usign`，25.12 用 `apk` adb 簽章。路由器上不需要 `--allow-untrusted`。

## 📦 軟體包清單

### ⚙️ 代理核心

| 軟體包 | 說明 |
| :--- | :--- |
| `dae` | eBPF 透明代理核心，kdae 分支（`olicesx/dae`），帶原生 API，安裝為 `/usr/bin/dae` |
| `honk` | `daeuniverse/honk` 的 eBPF 透明代理核心，相容 dae 設定語法，安裝為 `/usr/bin/honk-core` |
| `mihomo` | Mihomo（Clash.Meta）核心 |
| `sing-box` · `sing-box-tiny` | 通用代理平台，完整版與體積最佳化版 |
| `xray-core` | Xray-core |
| `hysteria` | Hysteria 2（v2.14.x） |
| `naiveproxy` | 基於 Chromium 網路堆疊的 naive 用戶端 |
| `tuic-client` | TUIC v5 用戶端 |
| `shadow-tls` | ShadowTLS v3 |
| `v2ray-plugin` · `xray-plugin` | Shadowsocks 的 SIP003 傳輸外掛 |
| `momo` | 基於 sing-box 的透明代理常駐程式，自帶 UCI 設定 |
| `nikki` | 基於 Mihomo 的透明代理常駐程式，自帶 UCI 設定 |

### 🖥️ LuCI 外掛

| 軟體包 | 面板 |
| :--- | :--- |
| `luci-app-daeuniverse` | DAE Universe——用一套介面同時管理 `honk` 與 `dae`，內建 Doona 面板 |
| `luci-app-nikki` | Nikki（Mihomo） |
| `luci-app-momo` | Momo（sing-box） |
| `luci-app-homeproxy` | HomeProxy——Sing-Box/TUN 代理平台 |
| `luci-app-openclash` | OpenClash |
| `luci-app-passwall` · `luci-app-passwall2` | PassWall 1 / 2 |
| `luci-app-ssr-plus` | SSR Plus+ |
| `luci-app-fchomo` | FullCombo Shark!——Mihomo 的靈活客製面板 |

每個面板還會產出各自的 `luci-i18n-*` 翻譯包（`zh-cn`、`zh-tw`、`ru`、`fa` 等），由 `luci.mk` 從各應用程式的 `.po` 檔直接產生。

### 🔀 Shadowsocks 系列

`shadowsocks-rust-{sslocal,ssserver,ssmanager,ssservice,ssurl}` ·
`shadowsocks-libev-{ss-local,ss-redir,ss-server,ss-tunnel,config,ss-rules}` ·
`shadowsocksr-libev-ssr-{check,local,nat,redir,server}` ·
`simple-obfs-{client,server}`

### 🌐 DNS、透明路由與工具

`chinadns-ng` · `dns2socks` · `dns2socks-rust` · `dns2tcp` · `ipt2socks` · `redsocks2` · `microsocks` ·
`tcping` · `geoview` · `v2ray-geoip` · `v2ray-geosite` ·
`3proxy` 及其 `3proxy-lib-{pam,pcre,ssl,strings,traffic,transparent}` 外掛與
`3proxy-mod-{ftppr,mycrypt,pop3p,proxy,smtpp,socks,tcppm,tlspr,udppm}` 模組 · `lua-neturl`

## 🚀 安裝

> [!WARNING]
> 安裝前請先**匯入簽章公鑰**（24.10 用 `key-build.pub`，25.12 用 `key-build.pem`），並按**目前架構與 OpenWrt 版本**選對源位址。**不要混用 24.10 與 25.12 的源**——兩者的套件格式與簽章方式不同。

### OpenWrt 24.10 — opkg

```sh
# 1. 匯入源公鑰
wget -O /tmp/key-build.pub https://opkg.tatalvpai.vip/key-build.pub
opkg-key add /tmp/key-build.pub

# 2. 按目前架構新增源
echo "src/gz helloworld https://opkg.tatalvpai.vip/openwrt-24.10/$(. /etc/openwrt_release ; echo $DISTRIB_ARCH)" \
  >> /etc/opkg/customfeeds.conf

# 3. 重新整理並安裝
opkg update
opkg install luci-app-daeuniverse honk
```

### OpenWrt 25.12 — apk

```sh
# 1. 匯入源公鑰
wget -O /etc/apk/keys/key-build.pem https://opkg.tatalvpai.vip/key-build.pem

# 2. 按目前架構新增源
echo "https://opkg.tatalvpai.vip/openwrt-25.12/$(cat /etc/apk/arch)/packages.adb" \
  >> /etc/apk/repositories.d/customfeeds.list

# 3. 重新整理並安裝
apk update
apk add luci-app-daeuniverse honk
```

兩套源分別用 `.github/keys/` 裡的金鑰簽章。裝完 LuCI 外掛**建議重新啟動一次**，讓新選單項目載入出來。

## 🧬 eBPF 核心需要核心 BTF

`dae` 與 `honk` 都是 **CO-RE eBPF** 程式，執行時需要目前核心的 **BTF** 資訊，來源二選一：

- `/sys/kernel/btf/vmlinux`——韌體核心開啟 `CONFIG_KERNEL_DEBUG_INFO_BTF=y` 時自帶；或
- 安裝 `vmlinux-btf` 包，與核心一起裝上。

希望不額外裝包就能跑這兩個核心的韌體，請在編譯時開啟：

```
CONFIG_KERNEL_CGROUP_BPF=y
CONFIG_KERNEL_BPF_EVENTS=y
CONFIG_KERNEL_KPROBES=y
CONFIG_KERNEL_KPROBE_EVENTS=y
CONFIG_KERNEL_DEBUG_INFO_BTF=y
```

`honk` 額外需要 `kmod-nft-queue`，`dae` 不需要。兩者都依賴 `kmod-sched-core`、`kmod-sched-bpf`、
`kmod-veth`、`v2ray-geoip`、`v2ray-geosite` 與 `ca-bundle`，這些會**隨包自動安裝**。

## 🛠️ 編譯進自己的韌體

```sh
# 1. 移除 openwrt feeds 裡會與本源衝突的包
rm -rf feeds/packages/net/{xray-core,v2ray-core,v2ray-geodata,sing-box}

# 2. 把本倉庫作為套件目錄加入
git clone https://github.com/MinimaxFlora/openwrt_helloworld package/helloworld

# 3. 使用 1.27.x 的 Go（與本源核心的建置版本一致）
rm -rf feeds/packages/lang/golang
git clone https://github.com/sbwml/packages_lang_golang -b 27.x feeds/packages/lang/golang
```

然後 `make menuconfig`，在 **Network → Web Servers/Proxies** 下勾選需要的包即可。只想打包其中一個核心時，
在 `luci-app-daeuniverse` 裡取消 `DAEU_WITH_HONK` 或 `DAEU_WITH_DAE`。

## 🏭 這個源是怎麼產出的

```
Actions → Build Packages → Run workflow
```

每次執行**三個 job**：

**`cores`**——2 個目標（`x86_64`、`aarch64_generic`）。`dae` 和 `honk` 屬於「二進位外殼包」：Makefile
只負責把 `dae/files/dae.bin`、`honk/files/honk-core.bin` 裝進 ipk，而產生這兩個檔案的指令碼需要一整套主機
工具鏈，OpenWrt SDK 容器裡恰恰沒有。所以先由 runner 把它們編出來，驗證是目標架構的**靜態 ELF**，再交給打包 job。

| 工具 | 用途 | 版本 |
| :--- | :--- | :--- |
| Go | `dae` 編譯與 `bpf2go` | 1.27.x（`GOTOOLCHAIN=auto` 跟隨 `go.mod`） |
| clang / llvm-strip | 產生 eBPF 物件、bindgen | 發行版自帶 LLVM |
| rustup stable + nightly | `honk-core` / `crates/honk-ebpf` | 取自 honk 自己的 `rust-toolchain.toml` |
| zig | `honk-core` 的 musl 交叉連結 | `0.17.1`（工作流程輸入可改） |
| cargo-zigbuild | musl 目標驅動 | 最新 |
| bpf-linker | aya eBPF 連結器 | `0.11.0` |

**`build`**——6 個組合：`x86_64`、`aarch64_generic`、`aarch64_cortex-a53` × `openwrt-24.10`、
`openwrt-25.12`。每個 job 複製本倉庫、注入對應架構的核心二進位檔，以 `ARCH=<架構>-<版本>` 呼叫
`sbwml/openwrt-gh-action-sdk`，最後**強制斷言** `dae`、`honk`、`luci-app-daeuniverse` 確實產出了包——
核心被靜默跳過會直接讓這次執行失敗，而不是發布一個缺件的源。

**`publish`**——重建並簽章全部索引，然後把一個全新的單次提交**強制推送**到 `opkg` 分支：

- 24.10：`ipkg-make-index.sh` → `Packages` → `gzip` → `usign -S` → `Packages.sig`
- 25.12：對每個 `.apk` 執行 `apk adbsign`（CI 建置金鑰是一次性的，必須用源私鑰重簽）→
  `apk mkndx --sign-key` 產生 `packages.adb`，同時產生 `index.json`

### 🗂️ 發布後的目錄結構（`opkg` 分支 = 站點根目錄）

```
opkg
├── openwrt-24.10/
│   ├── aarch64_cortex-a53/    # *.ipk + Packages / Packages.gz / Packages.sig
│   ├── aarch64_generic/
│   └── x86_64/
├── openwrt-25.12/
│   └── <arch>/                # *.apk + packages.adb / index.json
├── key-build.pub              # usign 公鑰（24.10）
├── key-build.pem              # EC P-256 公鑰（25.12）
├── CNAME · .nojekyll
└── index.html                 # Caddy 風格的目錄瀏覽頁
```

## 🔐 倉庫 Secrets 與 Pages 設定

| Secret | 用途 |
| :--- | :--- |
| `OPKG_PRIVATE_KEY` | usign 私鑰（`key-build.sec`），簽 24.10 索引 |
| `APK_PRIVATE_KEY` | EC P-256 私鑰（PEM），簽 25.12 的包與索引 |

Pages：源分支 `opkg`、目錄 `/`；自訂網域 `opkg.tatalvpai.vip`；DNS 是到 `minimaxflora.github.io` 的
CNAME，**必須關閉 Cloudflare 代理（灰雲）**，否則 GitHub 無法簽發憑證。GitHub Pages 沒有目錄瀏覽，所以
發布時用 `.github/pages/make_index.py` 為根目錄和每個 `版本/架構` 目錄重新產生 `index.html`。

> 6 個組合的產物合計約 **1 GB**，已經接近 GitHub Pages 的實際上限。如果繼續成長，可以裁剪矩陣或把源遷到自己的
> 物件儲存——除此之外不需要改動任何東西。

## 🙏 致謝

這裡的每個包都來自上游專案：OpenWrt、ImmortalWrt、daeuniverse、sbwml、QiuSimons、Xray、SagerNet、
MetaCubeX 以及許多其他貢獻者。本倉庫提供的是**打包方式、交叉編譯流程與分發管線**。每個包保留其上游授權，
源中繼資料本身不另行宣告授權。
