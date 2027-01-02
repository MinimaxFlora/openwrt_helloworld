<div align="center">

# OpenWrt HelloWorld

**The whole catalogue. Six SDK targets. One signed feed — rebuilt from source, not uploaded by hand.**

[![Build Packages](https://github.com/MinimaxFlora/openwrt_helloworld/actions/workflows/build-packages.yml/badge.svg?branch=master)](https://github.com/MinimaxFlora/openwrt_helloworld/actions/workflows/build-packages.yml)
![OpenWrt](https://img.shields.io/badge/OpenWrt-24.10%20%7C%2025.12-00A0E9?style=flat-square)
![Arch](https://img.shields.io/badge/arch-x86__64%20%7C%20aarch64-4B8BBE?style=flat-square)
![Feed](https://img.shields.io/badge/feed-usign%20%2B%20apk%20signed-success?style=flat-square)

[Software Source](https://opkg.tatalvpai.vip/)

[简体中文](README.md) · [繁體中文](README_zh_TW.md) · English · [日本語](README_ja.md) · [한국어](README_ko.md)

</div>

---

## ✨ Why this feed exists

`openwrt_helloworld` is a curated package feed for **OpenWrt and ImmortalWrt** that follows the projects people
actually run on a router: the eBPF transparent-proxy cores (`dae`, `honk`), the LuCI front-ends built around
them, and the full supporting cast of engines, DNS helpers and transparent-routing utilities.

There is **no hand-built binary** anywhere in this feed. Every `.ipk` and `.apk` below is produced by the public
workflow in this repository, compiled inside the **official OpenWrt SDK container** for the exact libc, kernel and
package-manager generation it targets, then **signed** on the runner and published over **HTTPS**.

- **The entire catalogue, on every target** — the **70 components** below plus the LuCI translation packages
  generated for each panel — across **3 architectures × 2 OpenWrt releases**.
- **Reproducible by construction** — the workflow is the only build system; read it, fork it, re-run it.
- **Signed indexes** — `usign` for 24.10, `apk` adb signing for 25.12. No `--allow-untrusted` on your router.

## 📦 Package catalogue

### ⚙️ Proxy cores

| Package | What it is |
| :--- | :--- |
| `dae` | eBPF transparent proxy engine, kdae branch (`olicesx/dae`), API-capable, ships `/usr/bin/dae` |
| `honk` | eBPF transparent proxy core from `daeuniverse/honk`, dae-compatible config, ships `/usr/bin/honk-core` |
| `mihomo` | Mihomo (Clash.Meta) kernel |
| `sing-box` · `sing-box-tiny` | The universal proxy platform, full and size-optimised builds |
| `xray-core` | Xray-core |
| `hysteria` | Hysteria 2 (v2.14.x) |
| `naiveproxy` | Chromium-network-stack naive client |
| `tuic-client` | TUIC v5 client |
| `shadow-tls` | ShadowTLS v3 |
| `v2ray-plugin` · `xray-plugin` | SIP003 transport plugins for Shadowsocks |
| `momo` | Transparent proxy daemon on sing-box, with its own UCI schema |
| `nikki` | Transparent proxy daemon on Mihomo, with its own UCI schema |

### 🖥️ LuCI applications

| Package | Panel |
| :--- | :--- |
| `luci-app-daeuniverse` | DAE Universe — one UI for both `honk` and `dae`, including the Doona dashboard |
| `luci-app-nikki` | Nikki (Mihomo) |
| `luci-app-momo` | Momo (sing-box) |
| `luci-app-homeproxy` | HomeProxy — Sing-Box/TUN proxy platform |
| `luci-app-openclash` | OpenClash |
| `luci-app-passwall` · `luci-app-passwall2` | PassWall 1 / 2 |
| `luci-app-ssr-plus` | SSR Plus+ |
| `luci-app-fchomo` | FullCombo Shark! — flexible Mihomo customisation |

Every panel also publishes its `luci-i18n-*` translation packages (`zh-cn`, `zh-tw`, `ru`, `fa`, …), built
straight from each app's `.po` files by `luci.mk`.

### 🔀 Shadowsocks family

`shadowsocks-rust-{sslocal,ssserver,ssmanager,ssservice,ssurl}` ·
`shadowsocks-libev-{ss-local,ss-redir,ss-server,ss-tunnel,config,ss-rules}` ·
`shadowsocksr-libev-ssr-{check,local,nat,redir,server}` ·
`simple-obfs-{client,server}`

### 🌐 DNS, transparent routing and utilities

`chinadns-ng` · `dns2socks` · `dns2socks-rust` · `dns2tcp` · `ipt2socks` · `redsocks2` · `microsocks` ·
`tcping` · `geoview` · `v2ray-geoip` · `v2ray-geosite` ·
`3proxy` with its `3proxy-lib-{pam,pcre,ssl,strings,traffic,transparent}` plugins and
`3proxy-mod-{ftppr,mycrypt,pop3p,proxy,smtpp,socks,tcppm,tlspr,udppm}` modules · `lua-neturl`

## 🚀 Install

> [!WARNING]
> Before installing, **import the signing public key** (`key-build.pub` for 24.10, `key-build.pem` for 25.12) and
> pick the feed URL for **your architecture and OpenWrt release**. **Do not mix the 24.10 and 25.12 feeds** —
> their package formats and signing schemes differ.

### OpenWrt 24.10 — opkg

```sh
# 1. trust the feed key
wget -O /tmp/key-build.pub https://opkg.tatalvpai.vip/key-build.pub
opkg-key add /tmp/key-build.pub

# 2. add the feed for your architecture
echo "src/gz helloworld https://opkg.tatalvpai.vip/openwrt-24.10/$(. /etc/openwrt_release ; echo $DISTRIB_ARCH)" \
  >> /etc/opkg/customfeeds.conf

# 3. refresh
opkg update
opkg install luci-app-daeuniverse honk
```

### OpenWrt 25.12 — apk

```sh
# 1. trust the feed key
wget -O /etc/apk/keys/key-build.pem https://opkg.tatalvpai.vip/key-build.pem

# 2. add the feed for your architecture
echo "https://opkg.tatalvpai.vip/openwrt-25.12/$(cat /etc/apk/arch)/packages.adb" \
  >> /etc/apk/repositories.d/customfeeds.list

# 3. refresh
apk update
apk add luci-app-daeuniverse honk
```

Both feeds are signed with keys that live in `.github/keys/`. A **reboot after installing a LuCI package is
recommended** so the new menu entries load.

## 🧬 The eBPF cores need kernel BTF

`dae` and `honk` are **CO-RE eBPF** programs. At runtime they need **BTF** for the running kernel, taken from either:

- `/sys/kernel/btf/vmlinux` — present when the firmware kernel is built with `CONFIG_KERNEL_DEBUG_INFO_BTF=y`, or
- the `vmlinux-btf` package, installed alongside the core.

Firmware kernels that want to run these cores without the extra package should enable:

```
CONFIG_KERNEL_CGROUP_BPF=y
CONFIG_KERNEL_BPF_EVENTS=y
CONFIG_KERNEL_KPROBES=y
CONFIG_KERNEL_KPROBE_EVENTS=y
CONFIG_KERNEL_DEBUG_INFO_BTF=y
```

`honk` additionally wants `kmod-nft-queue`; `dae` does not. Both need `kmod-sched-core`, `kmod-sched-bpf`,
`kmod-veth`, `v2ray-geoip`, `v2ray-geosite` and `ca-bundle`, which the packages **pull in automatically**.

## 🛠️ Build into your own firmware

```sh
# 1. drop the feed packages that would otherwise shadow this feed
rm -rf feeds/packages/net/{xray-core,v2ray-core,v2ray-geodata,sing-box}

# 2. add this repository as a package feed
git clone https://github.com/MinimaxFlora/openwrt_helloworld package/helloworld

# 3. use Go 1.27.x (the release the cores are built against)
rm -rf feeds/packages/lang/golang
git clone https://github.com/sbwml/packages_lang_golang -b 27.x feeds/packages/lang/golang
```

Then `make menuconfig`, pick your packages under **Network → Web Servers/Proxies**, and build. To select only
one of the two cores, untick `DAEU_WITH_HONK` or `DAEU_WITH_DAE` in `luci-app-daeuniverse`.

## 🏭 How the feed is produced

```
Actions → Build Packages → Run workflow
```

**Three jobs**, every run:

**`cores`** — 2 targets (`x86_64`, `aarch64_generic`). `dae` and `honk` are *binary wrapper* packages: their
Makefiles only install `dae/files/dae.bin` and `honk/files/honk-core.bin`, and the scripts that produce those
files need a complete host toolchain that the OpenWrt SDK container simply does not carry. So the runner builds
them first, verifies each binary is a **static ELF** for the right architecture, and hands them to the packaging job.

| Tool | Why | Pin |
| :--- | :--- | :--- |
| Go | `dae` build + `bpf2go` | 1.27.x (`GOTOOLCHAIN=auto` follows `go.mod`) |
| clang / llvm-strip | eBPF object generation, bindgen | distro LLVM |
| rustup stable + nightly | `honk-core` / `crates/honk-ebpf` | honk's own `rust-toolchain.toml` |
| zig | musl cross-linker for `honk-core` | `0.17.1` (workflow input) |
| cargo-zigbuild | musl target driver | latest |
| bpf-linker | aya eBPF linker | `0.11.0` |

**`build`** — 6 combinations: `x86_64`, `aarch64_generic`, `aarch64_cortex-a53` × `openwrt-24.10`,
`openwrt-25.12`. Each job clones the feed, injects the matching core binaries, and drives
`sbwml/openwrt-gh-action-sdk` with `ARCH=<arch>-<release>`. The job then **asserts** that `dae`, `honk` and
`luci-app-daeuniverse` actually produced a package — a silently skipped core fails the run instead of shipping
an incomplete feed.

**`publish`** — rebuilds every index, signs it, and **force-pushes** a single fresh commit to the `opkg` branch:

- 24.10: `ipkg-make-index.sh` → `Packages` → `gzip` → `usign -S` → `Packages.sig`
- 25.12: `apk adbsign` over every `.apk` (CI keys are ephemeral, so packages are re-signed with the feed key)
  → `apk mkndx --sign-key` → `packages.adb`, plus an `index.json` for tooling

### 🗂️ Published tree (`opkg` branch = site root)

```
opkg
├── openwrt-24.10/
│   ├── aarch64_cortex-a53/    # *.ipk + Packages / Packages.gz / Packages.sig
│   ├── aarch64_generic/
│   └── x86_64/
├── openwrt-25.12/
│   └── <arch>/                # *.apk + packages.adb / index.json
├── key-build.pub              # usign public key (24.10)
├── key-build.pem              # EC P-256 public key (25.12)
├── CNAME · .nojekyll
└── index.html                 # Caddy-style directory listings
```

## 🔐 Repository secrets and Pages

| Secret | Used for |
| :--- | :--- |
| `OPKG_PRIVATE_KEY` | usign private key (`key-build.sec`) — signs 24.10 indexes |
| `APK_PRIVATE_KEY` | EC P-256 private key (PEM) — signs 25.12 packages and index |

Pages: source branch `opkg`, directory `/`; custom domain `opkg.tatalvpai.vip`; DNS is a CNAME to
`minimaxflora.github.io` **with the Cloudflare proxy disabled (grey cloud)**, otherwise GitHub cannot issue the
certificate. GitHub Pages has no directory browsing, so `publish` regenerates `index.html` for the root and for
every `release/arch` directory via `.github/pages/make_index.py`.

> The six combinations total roughly **1 GB**, close to the practical GitHub Pages limit. If the site grows past it,
> trim the matrix or move the feed to your own object storage — nothing else has to change.

## 🙏 Credits

Every package here is the work of its upstream project — OpenWrt, ImmortalWrt, daeuniverse, sbwml, QiuSimons,
xray, SagerNet, MetaCubeX and many others. This repository contributes the **packaging, the cross-build plumbing
and the delivery pipeline**. Each package keeps its upstream license; there is no separate license for the feed
metadata itself.
