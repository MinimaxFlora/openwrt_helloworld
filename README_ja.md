<div align="center">

# OpenWrt HelloWorld

**カタログ全体。6 つの SDK ターゲット。署名付きフィード 1 つ——すべてソースから再ビルドされ、手作業でアップロードされたものはありません。**

[![Build Packages](https://github.com/MinimaxFlora/openwrt_helloworld/actions/workflows/build-packages.yml/badge.svg?branch=master)](https://github.com/MinimaxFlora/openwrt_helloworld/actions/workflows/build-packages.yml)
![OpenWrt](https://img.shields.io/badge/OpenWrt-24.10%20%7C%2025.12-00A0E9?style=flat-square)
![Arch](https://img.shields.io/badge/arch-x86__64%20%7C%20aarch64-4B8BBE?style=flat-square)
![Feed](https://img.shields.io/badge/feed-usign%20%2B%20apk%20signed-success?style=flat-square)

[ソフトウェアソース](https://opkg.tatalvpai.vip/)

[简体中文](README.md) · [繁體中文](README_zh_TW.md) · [English](README_en.md) · 日本語 · [한국어](README_ko.md)

</div>

---

## ✨ このフィードについて

`openwrt_helloworld` は **OpenWrt / ImmortalWrt** 向けに厳選されたパッケージフィードです。ルーターで実際に
使われるもの——eBPF 透過プロキシコア（`dae`、`honk`）、その周りに構築された LuCI フロントエンド、そして
エンジン、DNS ヘルパー、透過ルーティングユーティリティ一式——を収録しています。

このフィードには**手作業でビルドされたバイナリは一切ありません**。以下の `.ipk` / `.apk` はすべて、本リポジトリの
公開ワークフローで生成され、対象の libc、カーネル、パッケージマネージャ世代に合わせて**公式 OpenWrt SDK
コンテナ**内でコンパイルされ、runner 上で**署名**されたうえで **HTTPS** 経由で公開されます。

- **全ターゲットでカタログ全体**——以下の **70 コンポーネント**に各パネルの LuCI 翻訳パッケージを加えたものを、**3 アーキテクチャ × 2 つの OpenWrt リリース**で提供します。
- **構造上再現可能**——ワークフローが唯一のビルドシステムです。読むことも、fork することも、再実行することもできます。
- **署名付きインデックス**——24.10 は `usign`、25.12 は `apk` adb 署名。ルーターで `--allow-untrusted` は不要です。

## 📦 パッケージカタログ

### ⚙️ プロキシコア

| パッケージ | 説明 |
| :--- | :--- |
| `dae` | eBPF 透過プロキシエンジン、kdae ブランチ（`olicesx/dae`）、API 対応、`/usr/bin/dae` として配置 |
| `honk` | `daeuniverse/honk` の eBPF 透過プロキシコア、dae 互換設定、`/usr/bin/honk-core` として配置 |
| `mihomo` | Mihomo（Clash.Meta）カーネル |
| `sing-box` · `sing-box-tiny` | 汎用プロキシプラットフォーム、フル版とサイズ最適化版 |
| `xray-core` | Xray-core |
| `hysteria` | Hysteria 2（v2.14.x） |
| `naiveproxy` | Chromium ネットワークスタックの naive クライアント |
| `tuic-client` | TUIC v5 クライアント |
| `shadow-tls` | ShadowTLS v3 |
| `v2ray-plugin` · `xray-plugin` | Shadowsocks 向け SIP003 トランスポートプラグイン |
| `momo` | sing-box 上の透過プロキシデーモン、独自の UCI スキーマ付き |
| `nikki` | Mihomo 上の透過プロキシデーモン、独自の UCI スキーマ付き |

### 🖥️ LuCI アプリケーション

| パッケージ | パネル |
| :--- | :--- |
| `luci-app-daeuniverse` | DAE Universe——`honk` と `dae` の両方を 1 つの UI で、Doona ダッシュボード付き |
| `luci-app-nikki` | Nikki（Mihomo） |
| `luci-app-momo` | Momo（sing-box） |
| `luci-app-homeproxy` | HomeProxy——Sing-Box/TUN プロキシプラットフォーム |
| `luci-app-openclash` | OpenClash |
| `luci-app-passwall` · `luci-app-passwall2` | PassWall 1 / 2 |
| `luci-app-ssr-plus` | SSR Plus+ |
| `luci-app-fchomo` | FullCombo Shark!——柔軟な Mihomo カスタマイズ |

各パネルは `luci-i18n-*` 翻訳パッケージ（`zh-cn`、`zh-tw`、`ru`、`fa` など）も公開しており、`luci.mk` が
各アプリの `.po` ファイルから直接生成します。

### 🔀 Shadowsocks ファミリー

`shadowsocks-rust-{sslocal,ssserver,ssmanager,ssservice,ssurl}` ·
`shadowsocks-libev-{ss-local,ss-redir,ss-server,ss-tunnel,config,ss-rules}` ·
`shadowsocksr-libev-ssr-{check,local,nat,redir,server}` ·
`simple-obfs-{client,server}`

### 🌐 DNS、透過ルーティング、ユーティリティ

`chinadns-ng` · `dns2socks` · `dns2socks-rust` · `dns2tcp` · `ipt2socks` · `redsocks2` · `microsocks` ·
`tcping` · `geoview` · `v2ray-geoip` · `v2ray-geosite` ·
`3proxy` とその `3proxy-lib-{pam,pcre,ssl,strings,traffic,transparent}` プラグインおよび
`3proxy-mod-{ftppr,mycrypt,pop3p,proxy,smtpp,socks,tcppm,tlspr,udppm}` モジュール · `lua-neturl`

## 🚀 インストール

> [!WARNING]
> インストール前に**署名公開鍵をインポート**し（24.10 は `key-build.pub`、25.12 は `key-build.pem`）、
> **ご利用のアーキテクチャと OpenWrt リリース**に合ったフィード URL を選んでください。**24.10 と 25.12 の
> フィードを混用しないでください**——パッケージ形式と署名方式が異なります。

### OpenWrt 24.10 — opkg

```sh
# 1. フィード鍵を信頼する
wget -O /tmp/key-build.pub https://opkg.tatalvpai.vip/key-build.pub
opkg-key add /tmp/key-build.pub

# 2. アーキテクチャに合ったフィードを追加する
echo "src/gz helloworld https://opkg.tatalvpai.vip/openwrt-24.10/$(. /etc/openwrt_release ; echo $DISTRIB_ARCH)" \
  >> /etc/opkg/customfeeds.conf

# 3. 更新してインストール
opkg update
opkg install luci-app-daeuniverse honk
```

### OpenWrt 25.12 — apk

```sh
# 1. フィード鍵を信頼する
wget -O /etc/apk/keys/key-build.pem https://opkg.tatalvpai.vip/key-build.pem

# 2. アーキテクチャに合ったフィードを追加する
echo "https://opkg.tatalvpai.vip/openwrt-25.12/$(cat /etc/apk/arch)/packages.adb" \
  >> /etc/apk/repositories.d/customfeeds.list

# 3. 更新してインストール
apk update
apk add luci-app-daeuniverse honk
```

両フィードは `.github/keys/` にある鍵で署名されています。LuCI パッケージのインストール後は、新しいメニュー項目を
読み込むため**再起動が推奨**されます。

## 🧬 eBPF コアにはカーネル BTF が必要です

`dae` と `honk` は **CO-RE eBPF** プログラムです。実行時には稼働中カーネルの **BTF** が必要で、次のどちらかから取得します：

- `/sys/kernel/btf/vmlinux`——ファームウェアカーネルが `CONFIG_KERNEL_DEBUG_INFO_BTF=y` でビルドされている場合に存在します。または
- `vmlinux-btf` パッケージをコアと一緒にインストールします。

追加パッケージなしでこれらのコアを実行したいファームウェアカーネルでは、以下を有効にしてください：

```
CONFIG_KERNEL_CGROUP_BPF=y
CONFIG_KERNEL_BPF_EVENTS=y
CONFIG_KERNEL_KPROBES=y
CONFIG_KERNEL_KPROBE_EVENTS=y
CONFIG_KERNEL_DEBUG_INFO_BTF=y
```

`honk` には追加で `kmod-nft-queue` が必要で、`dae` には不要です。両方とも `kmod-sched-core`、`kmod-sched-bpf`、
`kmod-veth`、`v2ray-geoip`、`v2ray-geosite`、`ca-bundle` が必要ですが、これらはパッケージが**自動的に取得**します。

## 🛠️ 自分のファームウェアに組み込む

```sh
# 1. このフィードを覆い隠すフィードパッケージを削除する
rm -rf feeds/packages/net/{xray-core,v2ray-core,v2ray-geodata,sing-box}

# 2. 本リポジトリをパッケージフィードとして追加する
git clone https://github.com/MinimaxFlora/openwrt_helloworld package/helloworld

# 3. Go 1.27.x を使う（コアのビルド対象リリース）
rm -rf feeds/packages/lang/golang
git clone https://github.com/sbwml/packages_lang_golang -b 27.x feeds/packages/lang/golang
```

その後 `make menuconfig` で **Network → Web Servers/Proxies** の下からパッケージを選び、ビルドします。
2 つのコアのうち 1 つだけを選ぶ場合は、`luci-app-daeuniverse` で `DAEU_WITH_HONK` または `DAEU_WITH_DAE` のチェックを外してください。

## 🏭 フィードの生成方法

```
Actions → Build Packages → Run workflow
```

毎回**3 つのジョブ**が実行されます：

**`cores`**——2 ターゲット（`x86_64`、`aarch64_generic`）。`dae` と `honk` は*バイナリラッパー*パッケージです：
Makefile は `dae/files/dae.bin` と `honk/files/honk-core.bin` をインストールするだけであり、それらを生成する
スクリプトには OpenWrt SDK コンテナに含まれていない完全なホストツールチェーンが必要です。そのため runner が
まずビルドし、各バイナリが正しいアーキテクチャ向けの**静的 ELF** であることを検証してから、パッケージングジョブに渡します。

| ツール | 用途 | バージョン |
| :--- | :--- | :--- |
| Go | `dae` ビルド + `bpf2go` | 1.27.x（`GOTOOLCHAIN=auto` が `go.mod` に追従） |
| clang / llvm-strip | eBPF オブジェクト生成、bindgen | ディストリビューションの LLVM |
| rustup stable + nightly | `honk-core` / `crates/honk-ebpf` | honk 自身の `rust-toolchain.toml` |
| zig | `honk-core` 向け musl クロスリンカー | `0.17.1`（ワークフロー入力） |
| cargo-zigbuild | musl ターゲットドライバー | 最新 |
| bpf-linker | aya eBPF リンカー | `0.11.0` |

**`build`**——6 つの組み合わせ：`x86_64`、`aarch64_generic`、`aarch64_cortex-a53` × `openwrt-24.10`、
`openwrt-25.12`。各ジョブはフィードをクローンし、対応するコアバイナリを注入して、`ARCH=<arch>-<release>` で
`sbwml/openwrt-gh-action-sdk` を駆動します。その後、`dae`、`honk`、`luci-app-daeuniverse` が実際にパッケージを
生成したことを**アサート**します——コアが静かにスキップされると、不完全なフィードを出荷するのではなく実行が失敗します。

**`publish`**——すべてのインデックスを再構築して署名し、新しい単一コミットを `opkg` ブランチへ**強制プッシュ**します：

- 24.10：`ipkg-make-index.sh` → `Packages` → `gzip` → `usign -S` → `Packages.sig`
- 25.12：すべての `.apk` に対する `apk adbsign`（CI 鍵は一時的であるため、パッケージはフィード鍵で再署名されます）
  → `apk mkndx --sign-key` → `packages.adb`、さらにツール向けの `index.json`

### 🗂️ 公開ツリー（`opkg` ブランチ = サイトルート）

```
opkg
├── openwrt-24.10/
│   ├── aarch64_cortex-a53/    # *.ipk + Packages / Packages.gz / Packages.sig
│   ├── aarch64_generic/
│   └── x86_64/
├── openwrt-25.12/
│   └── <arch>/                # *.apk + packages.adb / index.json
├── key-build.pub              # usign 公開鍵（24.10）
├── key-build.pem              # EC P-256 公開鍵（25.12）
├── CNAME · .nojekyll
└── index.html                 # Caddy 形式のディレクトリ一覧
```

## 🔐 リポジトリシークレットと Pages

| Secret | 用途 |
| :--- | :--- |
| `OPKG_PRIVATE_KEY` | usign 秘密鍵（`key-build.sec`）——24.10 インデックスに署名 |
| `APK_PRIVATE_KEY` | EC P-256 秘密鍵（PEM）——25.12 パッケージとインデックスに署名 |

Pages：ソースブランチ `opkg`、ディレクトリ `/`；カスタムドメイン `opkg.tatalvpai.vip`；DNS は
`minimaxflora.github.io` への CNAME で、**Cloudflare プロキシを無効（グレー雲）にする必要**があります。
そうしないと GitHub が証明書を発行できません。GitHub Pages にはディレクトリ閲覧がないため、`publish` は
`.github/pages/make_index.py` を使ってルートと各 `release/arch` ディレクトリの `index.html` を再生成します。

> 6 つの組み合わせは合計約 **1 GB** で、GitHub Pages の実用上限に近づいています。サイトがそれを超えて大きくなる場合は、
> マトリクスを削減するか、フィードを自分のオブジェクトストレージへ移してください——それ以外は変更不要です。

## 🙏 クレジット

ここにあるパッケージはすべて上流プロジェクトの成果です——OpenWrt、ImmortalWrt、daeuniverse、sbwml、QiuSimons、
xray、SagerNet、MetaCubeX、その他多くの方々。本リポジトリが提供するのは**パッケージング、クロスビルドの配管、
配信パイプライン**です。各パッケージは上流のライセンスを保持し、フィードメタデータ自体に別途ライセンスはありません。
