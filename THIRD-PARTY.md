# 第三方组件与许可

TwoBar 本体以 **GPL-3.0** 发布（见 `LICENSE`）。它依赖或分发以下第三方组件：

## mihomo

- 项目：https://github.com/MetaCubeX/mihomo
- 许可证：GPL-3.0
- 用途：代理内核。`fetch-deps.sh` 下载官方 release 的 `mihomo-darwin-arm64` 二进制，未做修改。
- 发布版 `.app` 中打包了该二进制；对应源码可从上面的仓库获取。

## meta-rules-dat（GeoIP / GeoSite 数据）

- 项目：https://github.com/MetaCubeX/meta-rules-dat
- 许可证：GPL-3.0
- 用途：`geoip.metadb` 等地理解析数据，供内核匹配 `GEOIP,CN` 等规则。由 `fetch-deps.sh` 下载，不随源码仓库提交。

## SF Symbols

- 提供方：Apple Inc.
- 用途：界面图标通过系统 API（`NSImage(systemSymbolName:)`）加载，不随仓库分发图标字体文件。

## 图标

- 应用图标与菜单栏图标为本项目原创，由 `Tools/make-appicon.swift`、`Tools/make-menubar-icon.swift` 生成。

---

如果你再分发打包好的 `.app`，请一并保留本文件与 `LICENSE`。
