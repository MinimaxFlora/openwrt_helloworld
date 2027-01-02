<div align="center">

# OpenWrt HelloWorld

**전체 카탈로그. 6개의 SDK 타깃. 서명된 피드 하나 — 소스에서 다시 빌드하며, 수작업으로 업로드한 것은 없습니다.**

[![Build Packages](https://github.com/MinimaxFlora/openwrt_helloworld/actions/workflows/build-packages.yml/badge.svg?branch=master)](https://github.com/MinimaxFlora/openwrt_helloworld/actions/workflows/build-packages.yml)
![OpenWrt](https://img.shields.io/badge/OpenWrt-24.10%20%7C%2025.12-00A0E9?style=flat-square)
![Arch](https://img.shields.io/badge/arch-x86__64%20%7C%20aarch64-4B8BBE?style=flat-square)
![Feed](https://img.shields.io/badge/feed-usign%20%2B%20apk%20signed-success?style=flat-square)

[소프트웨어 소스](https://opkg.tatalvpai.vip/)

[简体中文](README.md) · [繁體中文](README_zh_TW.md) · [English](README_en.md) · [日本語](README_ja.md) · 한국어

</div>

---

## ✨ 이 피드가 존재하는 이유

`openwrt_helloworld`는 **OpenWrt와 ImmortalWrt**를 위한 엄선된 패키지 피드로, 라우터에서 실제로 실행되는
프로젝트를 따릅니다: eBPF 투명 프록시 코어(`dae`, `honk`), 그 주변에 구축된 LuCI 프런트엔드, 그리고 엔진,
DNS 도우미, 투명 라우팅 유틸리티 전체입니다.

이 피드에는 **수작업으로 빌드한 바이너리가 전혀 없습니다**. 아래의 모든 `.ipk`와 `.apk`는 이 저장소의 공개
워크플로로 생성되며, 대상 libc, 커널, 패키지 관리자 세대에 맞춰 **공식 OpenWrt SDK 컨테이너** 안에서 컴파일된 뒤
runner에서 **서명**되어 **HTTPS**로 게시됩니다.

- **모든 타깃에서 전체 카탈로그** — 아래 **70개 구성 요소**에 각 패널의 LuCI 번역 패키지를 더한 것을 **3개 아키텍처 × 2개 OpenWrt 릴리스**로 제공합니다.
- **구조적으로 재현 가능** — 워크플로가 유일한 빌드 시스템입니다. 읽고, fork하고, 다시 실행할 수 있습니다.
- **서명된 인덱스** — 24.10은 `usign`, 25.12는 `apk` adb 서명. 라우터에서 `--allow-untrusted`가 필요 없습니다.

## 📦 패키지 카탈로그

### ⚙️ 프록시 코어

| 패키지 | 설명 |
| :--- | :--- |
| `dae` | eBPF 투명 프록시 엔진, kdae 브랜치(`olicesx/dae`), API 지원, `/usr/bin/dae`로 설치 |
| `honk` | `daeuniverse/honk`의 eBPF 투명 프록시 코어, dae 호환 설정, `/usr/bin/honk-core`로 설치 |
| `mihomo` | Mihomo(Clash.Meta) 커널 |
| `sing-box` · `sing-box-tiny` | 범용 프록시 플랫폼, 전체 버전과 크기 최적화 버전 |
| `xray-core` | Xray-core |
| `hysteria` | Hysteria 2(v2.14.x) |
| `naiveproxy` | Chromium 네트워크 스택 기반 naive 클라이언트 |
| `tuic-client` | TUIC v5 클라이언트 |
| `shadow-tls` | ShadowTLS v3 |
| `v2ray-plugin` · `xray-plugin` | Shadowsocks용 SIP003 전송 플러그인 |
| `momo` | sing-box 위의 투명 프록시 데몬, 자체 UCI 스키마 포함 |
| `nikki` | Mihomo 위의 투명 프록시 데몬, 자체 UCI 스키마 포함 |

### 🖥️ LuCI 애플리케이션

| 패키지 | 패널 |
| :--- | :--- |
| `luci-app-daeuniverse` | DAE Universe — `honk`와 `dae`를 하나의 UI로, Doona 대시보드 포함 |
| `luci-app-nikki` | Nikki(Mihomo) |
| `luci-app-momo` | Momo(sing-box) |
| `luci-app-homeproxy` | HomeProxy — Sing-Box/TUN 프록시 플랫폼 |
| `luci-app-openclash` | OpenClash |
| `luci-app-passwall` · `luci-app-passwall2` | PassWall 1 / 2 |
| `luci-app-ssr-plus` | SSR Plus+ |
| `luci-app-fchomo` | FullCombo Shark! — 유연한 Mihomo 사용자 지정 |

모든 패널은 `luci-i18n-*` 번역 패키지(`zh-cn`, `zh-tw`, `ru`, `fa` 등)도 게시하며, `luci.mk`가 각 앱의
`.po` 파일에서 직접 빌드합니다.

### 🔀 Shadowsocks 패밀리

`shadowsocks-rust-{sslocal,ssserver,ssmanager,ssservice,ssurl}` ·
`shadowsocks-libev-{ss-local,ss-redir,ss-server,ss-tunnel,config,ss-rules}` ·
`shadowsocksr-libev-ssr-{check,local,nat,redir,server}` ·
`simple-obfs-{client,server}`

### 🌐 DNS, 투명 라우팅 및 유틸리티

`chinadns-ng` · `dns2socks` · `dns2socks-rust` · `dns2tcp` · `ipt2socks` · `redsocks2` · `microsocks` ·
`tcping` · `geoview` · `v2ray-geoip` · `v2ray-geosite` ·
`3proxy`와 그 `3proxy-lib-{pam,pcre,ssl,strings,traffic,transparent}` 플러그인 및
`3proxy-mod-{ftppr,mycrypt,pop3p,proxy,smtpp,socks,tcppm,tlspr,udppm}` 모듈 · `lua-neturl`

## 🚀 설치

> [!WARNING]
> 설치 전에 **서명 공개 키를 가져오고**(24.10은 `key-build.pub`, 25.12는 `key-build.pem`),
> **사용 중인 아키텍처와 OpenWrt 릴리스**에 맞는 피드 URL을 선택하세요. **24.10과 25.12 피드를 섞어 쓰지
> 마세요** — 패키지 형식과 서명 방식이 다릅니다.

### OpenWrt 24.10 — opkg

```sh
# 1. 피드 키를 신뢰합니다
wget -O /tmp/key-build.pub https://opkg.tatalvpai.vip/key-build.pub
opkg-key add /tmp/key-build.pub

# 2. 아키텍처에 맞는 피드를 추가합니다
echo "src/gz helloworld https://opkg.tatalvpai.vip/openwrt-24.10/$(. /etc/openwrt_release ; echo $DISTRIB_ARCH)" \
  >> /etc/opkg/customfeeds.conf

# 3. 새로고침하고 설치합니다
opkg update
opkg install luci-app-daeuniverse honk
```

### OpenWrt 25.12 — apk

```sh
# 1. 피드 키를 신뢰합니다
wget -O /etc/apk/keys/key-build.pem https://opkg.tatalvpai.vip/key-build.pem

# 2. 아키텍처에 맞는 피드를 추가합니다
echo "https://opkg.tatalvpai.vip/openwrt-25.12/$(cat /etc/apk/arch)/packages.adb" \
  >> /etc/apk/repositories.d/customfeeds.list

# 3. 새로고침하고 설치합니다
apk update
apk add luci-app-daeuniverse honk
```

두 피드 모두 `.github/keys/`에 있는 키로 서명됩니다. LuCI 패키지를 설치한 뒤에는 새 메뉴 항목이 로드되도록
**재부팅을 권장**합니다.

## 🧬 eBPF 코어에는 커널 BTF가 필요합니다

`dae`와 `honk`는 **CO-RE eBPF** 프로그램입니다. 실행 시 실행 중인 커널의 **BTF**가 필요하며, 다음 중 하나에서 가져옵니다:

- `/sys/kernel/btf/vmlinux` — 펌웨어 커널이 `CONFIG_KERNEL_DEBUG_INFO_BTF=y`로 빌드된 경우 존재합니다. 또는
- 코어와 함께 설치되는 `vmlinux-btf` 패키지입니다.

추가 패키지 없이 이 코어를 실행하려는 펌웨어 커널은 다음을 활성화해야 합니다:

```
CONFIG_KERNEL_CGROUP_BPF=y
CONFIG_KERNEL_BPF_EVENTS=y
CONFIG_KERNEL_KPROBES=y
CONFIG_KERNEL_KPROBE_EVENTS=y
CONFIG_KERNEL_DEBUG_INFO_BTF=y
```

`honk`에는 추가로 `kmod-nft-queue`가 필요하고, `dae`에는 필요하지 않습니다. 둘 다 `kmod-sched-core`,
`kmod-sched-bpf`, `kmod-veth`, `v2ray-geoip`, `v2ray-geosite`, `ca-bundle`이 필요하며, 패키지가 이를
**자동으로 가져옵니다**.

## 🛠️ 자체 펌웨어에 빌드하기

```sh
# 1. 이 피드를 가릴 피드 패키지를 제거합니다
rm -rf feeds/packages/net/{xray-core,v2ray-core,v2ray-geodata,sing-box}

# 2. 이 저장소를 패키지 피드로 추가합니다
git clone https://github.com/MinimaxFlora/openwrt_helloworld package/helloworld

# 3. Go 1.27.x를 사용합니다(코어가 빌드되는 릴리스)
rm -rf feeds/packages/lang/golang
git clone https://github.com/sbwml/packages_lang_golang -b 27.x feeds/packages/lang/golang
```

그다음 `make menuconfig`에서 **Network → Web Servers/Proxies** 아래에서 패키지를 선택하고 빌드합니다.
두 코어 중 하나만 선택하려면 `luci-app-daeuniverse`에서 `DAEU_WITH_HONK` 또는 `DAEU_WITH_DAE`를 해제하세요.

## 🏭 피드가 생성되는 방식

```
Actions → Build Packages → Run workflow
```

매 실행마다 **세 가지 작업**이 있습니다:

**`cores`** — 타깃 2개(`x86_64`, `aarch64_generic`). `dae`와 `honk`는 *바이너리 래퍼* 패키지입니다:
Makefile은 `dae/files/dae.bin`과 `honk/files/honk-core.bin`을 설치할 뿐이며, 그 파일을 만드는 스크립트에는
OpenWrt SDK 컨테이너에 없는 완전한 호스트 도구 체인이 필요합니다. 그래서 runner가 먼저 빌드하고, 각 바이너리가
올바른 아키텍처용 **정적 ELF**인지 검증한 뒤 패키징 작업에 넘깁니다.

| 도구 | 용도 | 버전 |
| :--- | :--- | :--- |
| Go | `dae` 빌드 + `bpf2go` | 1.27.x(`GOTOOLCHAIN=auto`가 `go.mod`를 따름) |
| clang / llvm-strip | eBPF 객체 생성, bindgen | 배포판 LLVM |
| rustup stable + nightly | `honk-core` / `crates/honk-ebpf` | honk 자체의 `rust-toolchain.toml` |
| zig | `honk-core`용 musl 크로스 링커 | `0.17.1`(워크플로 입력) |
| cargo-zigbuild | musl 타깃 드라이버 | 최신 |
| bpf-linker | aya eBPF 링커 | `0.11.0` |

**`build`** — 6가지 조합: `x86_64`, `aarch64_generic`, `aarch64_cortex-a53` × `openwrt-24.10`,
`openwrt-25.12`. 각 작업은 피드를 클론하고, 맞는 코어 바이너리를 주입한 뒤, `ARCH=<arch>-<release>`로
`sbwml/openwrt-gh-action-sdk`를 실행합니다. 그다음 `dae`, `honk`, `luci-app-daeuniverse`가 실제로 패키지를
만들었는지 **단언**합니다 — 코어가 조용히 건너뛰어지면 불완전한 피드를 내보내는 대신 실행이 실패합니다.

**`publish`** — 모든 인덱스를 다시 만들고 서명한 뒤, 새로운 단일 커밋을 `opkg` 브랜치에 **강제 푸시**합니다:

- 24.10: `ipkg-make-index.sh` → `Packages` → `gzip` → `usign -S` → `Packages.sig`
- 25.12: 모든 `.apk`에 대한 `apk adbsign`(CI 키는 임시이므로 패키지는 피드 키로 다시 서명됩니다)
  → `apk mkndx --sign-key` → `packages.adb`, 도구용 `index.json` 포함

### 🗂️ 게시 트리(`opkg` 브랜치 = 사이트 루트)

```
opkg
├── openwrt-24.10/
│   ├── aarch64_cortex-a53/    # *.ipk + Packages / Packages.gz / Packages.sig
│   ├── aarch64_generic/
│   └── x86_64/
├── openwrt-25.12/
│   └── <arch>/                # *.apk + packages.adb / index.json
├── key-build.pub              # usign 공개 키(24.10)
├── key-build.pem              # EC P-256 공개 키(25.12)
├── CNAME · .nojekyll
└── index.html                 # Caddy 스타일 디렉터리 목록
```

## 🔐 저장소 시크릿과 Pages

| Secret | 용도 |
| :--- | :--- |
| `OPKG_PRIVATE_KEY` | usign 개인 키(`key-build.sec`) — 24.10 인덱스 서명 |
| `APK_PRIVATE_KEY` | EC P-256 개인 키(PEM) — 25.12 패키지와 인덱스 서명 |

Pages: 소스 브랜치 `opkg`, 디렉터리 `/`; 사용자 지정 도메인 `opkg.tatalvpai.vip`; DNS는
`minimaxflora.github.io`를 가리키는 CNAME이며, **Cloudflare 프록시를 꺼야(회색 구름)** 합니다. 그렇지 않으면
GitHub가 인증서를 발급할 수 없습니다. GitHub Pages에는 디렉터리 탐색이 없으므로, `publish`는
`.github/pages/make_index.py`를 통해 루트와 모든 `release/arch` 디렉터리의 `index.html`을 다시 생성합니다.

> 여섯 가지 조합은 합계 약 **1 GB**로, GitHub Pages의 실질적인 한계에 가깝습니다. 사이트가 그 이상 커지면
> 매트릭스를 줄이거나 피드를 자체 객체 스토리지로 옮기세요 — 그 외에는 바꿀 것이 없습니다.

## 🙏 크레딧

여기의 모든 패키지는 업스트림 프로젝트의 작업입니다 — OpenWrt, ImmortalWrt, daeuniverse, sbwml, QiuSimons,
xray, SagerNet, MetaCubeX 및 그 외 많은 분들. 이 저장소는 **패키징, 크로스 빌드 배관, 전달 파이프라인**을
기여합니다. 각 패키지는 업스트림 라이선스를 유지하며, 피드 메타데이터 자체에는 별도 라이선스가 없습니다.
