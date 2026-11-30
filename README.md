<div align="center">

<img src="docs/icon.png" width="120" alt="TwoBar">

<h1>TwoBar</h1>

<p><b>macOS 菜单栏代理客户端 · 出国 / 回国双向分流</b></p>

<p>
<img src="https://img.shields.io/badge/license-GPL--3.0-blue.svg" alt="license">
<img src="https://img.shields.io/badge/platform-macOS%2013%2B%20%C2%B7%20arm64-lightgrey.svg" alt="platform">
<img src="https://img.shields.io/badge/privacy-100%25%20local-brightgreen.svg" alt="privacy">
<img src="https://img.shields.io/badge/Electron-free-success.svg" alt="no electron">
<img src="https://img.shields.io/badge/version-v1.0.0-orange.svg" alt="version">
</p>

</div>

---

> **小、好看、顺手、原生。**
> 一个不臃肿的 macOS 代理工具：Swift + AppKit 写成原生菜单栏 App，内核用 mihomo。
> 没有 Electron、没有 WebView、没有 Dock 图标，也没有账号和遥测——配置和数据都留在你自己的 Mac 上。

**当前版本：v1.0.0** · 首次开源

<div align="center">
  <img src="docs/screenshots/main.png" width="360" alt="TwoBar 主界面">
</div>

---

## 为什么做 TwoBar

用过的代理客户端大多功能齐全，但代价是体积和资源占用：一个网页壳套上 Chromium，动辄上百 MB，常驻内存比很多大型 App 还高。

TwoBar 的目标很简单——**只把代理这件事做好，并且做得轻**：

| | TwoBar | 常见 Electron 客户端 |
|---|---|---|
| App 本体 | **不到 3 MB**（内核另计） | 80–150 MB |
| 运行时 | 无，不依赖 Node / WebView | 自带 Chromium |
| 界面 | 原生 AppKit + 系统材质 | 网页渲染 |
| 形态 | 菜单栏 agent，无 Dock 图标 | 常有主窗口、Dock 图标 |
| 数据 | 全部在本机，无账号、无遥测 | 视实现而定 |

- **小**：可执行文件约 1.2 MB，没有第三方 UI 库、没有包管理器依赖。
- **美观**：原生半透明浮窗、系统字体与 SF Symbols，动效克制，深色浅色都跟系统走。
- **方便**：点菜单栏图标就能开关、切节点、切换分应用，不用打开一个"大软件"。
- **原生**：`NSStatusItem` + `NSPopover` + `NSVisualEffectView`，系统代理、授权、菜单栏行为都是 macOS 原生的。

还有一点和大多数客户端不一样：**出国 / 回国，一键切方向**。

---

## 出国 / 回国

| 方向 | 适用场景 | 流量怎么走 |
|---|---|---|
| **出国模式**（默认） | 人在国内 | 国内网站/IP 直连，国外走代理；内网永远直连 |
| **回国模式** | 人在国外 | 国内网站/IP 走代理，国外直连；内网永远直连 |

切换会热重载内核，不用重启代理。回国模式需要把订阅切到**国内线路**。

<div align="center">
  <img src="docs/screenshots/mode.png" width="360" alt="分流方向">
  <img src="docs/screenshots/main-home.png" width="360" alt="回国模式">
</div>

---

## 功能

- **菜单栏常驻**：点击图标弹出浮窗，无 Dock 图标、无主窗口打扰。
- **整条主开关**：点一下启动 / 关闭；运行状态有柔和的绿色反馈，启动中禁止重复点击。
- **实时状态**：已连接、拉取订阅、启动内核、设置系统代理、等待系统授权、刷新节点、失败、端口被占用——全部来自真实状态机，错误不会被普通提示覆盖。
- **多订阅**：命名保存多个订阅，手动切换当前订阅；切换失败自动回滚到上一个可用订阅。
- **节点与自动切换**：延迟测试、手动选点（自动暂停自动切换）、节点池配置、切换历史。
- **分应用代理**：通过系统文件选择器手动添加 `.app`，按进程名精确匹配；应用被移动/删除时会提示并从规则中剔除。
- **插件开关**：Steam、学术、OneDrive、B 站/爱奇艺、Cloudflare、广告拦截、动画疯、国内直连等，对应订阅里的分组。
- **系统代理自愈**：启动后校验真实生效；运行中每 10 秒复查，被其他软件关掉会自动重新应用。
- **安全收尾**：修改系统代理前保存原始状态，退出/崩溃恢复时还原，而不是简单关掉。

<div align="center">
  <img src="docs/screenshots/main-waiting.png" width="360" alt="等待系统授权">
  <img src="docs/screenshots/apps.png" width="360" alt="分应用代理">
</div>

---

## 安装

要求：macOS 13+，Apple Silicon（arm64）。

1. 从 [Releases](../../releases) 下载 `TwoBar-<版本>.zip`。
2. 解压后双击 `安装 TwoBar.command`：复制到 `~/Applications`、去掉隔离属性并启动。
3. 如果之前用的是旧名字 **YCB VPN** 的版本：先从它的菜单退出，再安装 TwoBar。
   旧设置、订阅缓存和内核配置会在第一次启动时自动从
   `~/Library/Application Support/YCBVPN/` 迁移到 `~/Library/Application Support/TwoBar/`。
   不要让两个版本同时运行：它们会抢 7890 端口。
4. 首次打开被 Gatekeeper 拦截时：右键 App →「打开」，或执行
   `xattr -dr com.apple.quarantine ~/Applications/TwoBar.app`。

> 发布包是 ad-hoc 签名、未公证。介意的话可以按下面的步骤自己编译。

## 从源码构建

只需要 **Xcode Command Line Tools**（`xcode-select --install`），不需要完整 Xcode、没有 `.xcodeproj`、没有 CocoaPods / SPM 依赖。

```bash
./fetch-deps.sh     # 下载 mihomo 内核 + GeoIP 数据到 Resources/
./build.sh          # 编译并生成 dist/TwoBar.app（ad-hoc 签名）
./package.sh        # 可选：生成分发包 zip
```

## 使用

1. 点菜单栏图标 →「订阅链接」→ 填名称和订阅地址 →「添加订阅」。
2. 点列表里的订阅切换为当前使用，再点底部「刷新节点」。
3. 回到主界面点整条开关启动代理。
4. 需要时在「代理模式 → 分流方向」切换出国 / 回国。

数据都在 `~/Library/Application Support/TwoBar/`：

| 数据 | 位置 |
|---|---|
| 设置（订阅、节点、插件、方向） | `settings.json` |
| 每个订阅的缓存 | `subscriptions/<id>.yaml` |
| 生成的配置 / 内核家目录 | `mihomo/` |
| 日志 | `logs/`（`app.log`、`system-proxy.log`、`mihomo-core.log`） |

没有账号、没有遥测、不联网上报；订阅地址只存在本机，日志不会记录完整地址。

---

## 实现要点

```
App/
├── Support/   路径、设置、Shell、日志
├── Core/      Clash 配置解析、规则生成、订阅、内核生命周期、系统代理、进程枚举
├── Engine/    VPNEngine：状态机 + 全部业务编排（UI 无关）
├── UI/        AppKit 浮窗、六个详情页、节点池窗口
└── Tools/     自检 / 诊断 / 界面快照
```

几个不看代码容易踩的坑（都已在实现里处理）：

1. **内核不能直接用 `Process` 启动。** macOS 27 起，直系子进程读到的 socket 表会被截断，`PROCESS-NAME` 规则静默失效。必须用 `sh -c '… & exit 0'` 让 launchd 收养内核。
2. **控制接口就绪 ≠ 代理端口可用。** 端口被别的代理客户端占用时，mihomo 只在日志里报 bind 失败、进程仍然活着；启动后会确认代理端口确实由本内核监听。
3. **系统代理要校验、要还原。** `networksetup -setwebproxy` 不会自动打开 state；退出/崩溃要还原原始设置，而不是简单关掉。
4. **规则目标不是最后一个字段。** `IP-CIDR,x,y,no-resolve` 的最后一段是修饰符；按规则类型取目标下标。
5. **回国模式不是简单反转。** 只保留订阅里的「国内」与「拦截」规则并改走代理，国外规则丢弃，再补 `DOMAIN-SUFFIX,cn` / `GEOIP,CN` 兜底；内网地址始终直连。

更细的开发说明见 [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md)。

## 已知限制

- 只编译 arm64（Apple Silicon），不支持 Intel。
- 回国模式与「分应用代理」互斥。
- 回国模式依赖域名 / IP 判定；极少数国内站点解析到海外 CDN 时可能被当作国外直连。
- 扩展插件只有入口占位，安装机制尚未实现。
- 订阅的编辑 / 删除暂未提供。
- 发布包为 ad-hoc 签名，其他 Mac 首次打开需要右键打开或去隔离。

## 隐私与免责

- 所有配置、订阅、日志均在本机；没有服务器、没有统计上报。
- 日志只记录阶段、耗时和错误类别，不记录订阅地址、密钥或密码。
- 本项目仅供学习与个人网络管理使用。请遵守你所在国家/地区的法律法规以及所使用服务商的条款。
  作者不对因使用本软件造成的任何后果负责。

## 许可证

[GPL-3.0](LICENSE)。内核 mihomo 与 GeoIP 数据的许可见 [THIRD-PARTY.md](THIRD-PARTY.md)。

## 贡献

Issue / PR 都欢迎。改规则生成或内核启停前，请先读 [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md)，并跑一遍 `--selftest`；
提交前不要包含 `Resources/mihomo`、`Resources/geoip.metadb` 以及含真实节点的订阅文件。

## 发布到 GitHub

本目录已经是初始化好的 git 仓库，源码已暂存（内核、GeoIP、构建产物、真实订阅都已忽略）：

```bash
git config user.name  "你的名字"
git config user.email "you@example.com"
git commit -m "Initial commit: TwoBar 1.0.0"
git branch -M main
git remote add origin git@github.com:ratehop/TwoBar.git
git push -u origin main
```

建议的仓库描述：`macOS 菜单栏代理客户端，mihomo 内核，支持出国 / 回国双向分流`。
建议 topics：`macos` `swift` `appkit` `mihomo` `proxy` `menu-bar` `split-tunneling`。
