<div align="center">

  <h1>🚀 OpenWrt HelloWorld</h1>
  <p><b>专为 OpenWrt / ImmortalWrt 打造的纯净、高频同步插件集合仓库</b></p>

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

> 💡 **注**：以上列表可根据你仓库实际包含的包名微调，未包含的直接删去对应行即可。

---

### 🛠️ 使用方法

```shell
# 移除 openwrt feeds 自带的核心包
rm -rf feeds/packages/net/{xray-core,v2ray-core,v2ray-geodata,sing-box}
git clone https://github.com/MinimaxFlora/openwrt_helloworld package/helloworld

# 更新 golang 1.27 版本
rm -rf feeds/packages/lang/golang
git clone https://github.com/sbwml/packages_lang_golang -b 27.x feeds/packages/lang/golang
```
