# TwoBar

**macOS 菜单栏代理客户端 · 出国 / 回国双向分流**

Swift + AppKit 原生实现，内核使用 [mihomo](https://github.com/MetaCubeX/mihomo)。没有 Electron、没有 Dock 图标，所有数据留在本机。

![主界面](docs/screenshots/main.png)

---

## 为什么做这个

大多数图形客户端默认只有一种分流方向：国内直连、国外走代理（**出国模式**）。
但人在国外时，需求正好相反：只想让国内网站走国内线路，国外流量用当地宽带（**回国模式**）。

TwoBar 把这两个方向做成一个开关：

| 方向 | 适用场景 | 流量怎么走 |
|---|---|---|
| 出国模式（默认） | 人在国内 | 国内网站/IP 直连，国外走代理；内网永远直连 |
| 回国模式 | 人在国外 | 国内网站/IP 走代理，国外直连；内网永远直连 |

切换方向会热重载内核，不需要重启代理。回国模式需要把订阅切到**国内线路**。

---

## 功能

- **菜单栏常驻**：点击图标弹浮窗，无 Dock 图标、无主窗口打扰。
- **整条主开关**：点一下启动 / 关闭，运行状态有柔和的绿色反馈。
- **实时状态**：已连接、启动阶段、等待系统授权、刷新中、设置失败、端口被占用，全部来自真实状态机，失败不会被普通提示覆盖。
- **多订阅**：命名保存多个订阅，手动切换当前订阅；切换失败会回滚到上一个可用订阅。
- **节点与自动切换**：节点延迟测试、手动选点（自动暂停自动切换）、节点池配置、切换历史。
- **分应用代理**：手动添加 `.app`（系统文件选择器），按进程名精确匹配；应用被移动/删除时会提示并从规则中剔除。
- **插件开关**：Steam、学术、OneDrive、B 站/爱奇艺、Cloudflare、广告拦截、动画疯、国内直连等，对应订阅里的分组。
- **系统代理自愈**：启动后校验真实生效，运行中每 10 秒复查；被其他软件关掉会自动重新应用。
- **安全收尾**：修改系统代理前保存原始状态，退出/崩溃恢复时还原，不只关掉。

界面截图：

| 等待系统授权 | 回国模式 |
|---|---|
| ![等待授权](docs/screenshots/main-waiting.png) | ![回国模式](docs/screenshots/main-home.png) |

| 分流方向 | 分应用代理 |
|---|---|
| ![分流方向](docs/screenshots/mode.png) | ![分应用代理](docs/screenshots/apps.png) |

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

> 发布包使用 ad-hoc 签名，未公证。介意的话可以按下面的步骤自己编译。

## 从源码构建

只需要 **Xcode Command Line Tools**（`xcode-select --install`），不需要完整 Xcode。

```bash
./fetch-deps.sh     # 下载 mihomo 内核 + GeoIP 数据到 Resources/
./build.sh          # 编译并生成 dist/TwoBar.app（含 ad-hoc 签名）
./package.sh        # 可选：生成分发包 zip
```

单独运行：

```bash
open "dist/TwoBar.app"
```

## 使用

1. 点菜单栏图标 →「订阅链接」→ 填入名称和订阅地址 →「添加订阅」。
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

没有账号、没有遥测、不联网上报；订阅地址只存在本机（日志不会记录完整地址）。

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

1. **内核不能直接用 `Process` 启动。**
   macOS 27 起，直系子进程读到的 socket 表会被截断，`PROCESS-NAME` 规则静默失效。
   必须用 `sh -c '… & exit 0'` 让 launchd 收养内核。
2. **控制接口就绪 ≠ 代理端口可用。**
   端口被别的代理客户端占用时，mihomo 只在日志里报 bind 失败、进程仍然活着。
   启动后会确认代理端口确实由本内核监听。
3. **系统代理要校验、要还原。**
   `networksetup -setwebproxy` 不会自动打开 state；退出/崩溃要还原原始设置，
   而不是简单关掉。
4. **规则目标不是最后一个字段。**
   `IP-CIDR,x,y,no-resolve` 的最后一段是修饰符；按规则类型取目标下标。
5. **回国模式不是简单反转。**
   只保留订阅里的「国内」与「拦截」规则并改走代理，国外规则丢弃，再补
   `DOMAIN-SUFFIX,cn` / `GEOIP,CN` 兜底；内网地址始终直连。

### 分流规则怎么生成

- **出国模式**：订阅规则 → 被规则命中的国内 IP 直连兜底（`GEOIP,CN,DIRECT`）→ `MATCH,PROXY`。
- **回国模式**：内网直连规则 → 用户自定义规则 → 订阅里的国内/拦截规则（国内改走 `PROXY`）→
  `DOMAIN-SUFFIX,cn,PROXY` → `GEOIP,CN,PROXY` → `MATCH,DIRECT`。

生成后会自检「每条规则的目标是否存在」，再用 `mihomo -t` 校验，避免内核启动失败。

---

## 命令行与调试

```bash
# 诊断端口 / 残留内核
"dist/TwoBar.app/Contents/MacOS/TwoBar" --diag

# 用示例订阅自检规则生成 + mihomo -t
"dist/TwoBar.app/Contents/MacOS/TwoBar" --selftest Resources/sample-nodes.example.yaml

# 启动后自动开代理
"dist/TwoBar.app/Contents/MacOS/TwoBar" --start
```

开发用环境变量：

| 变量 | 作用 |
|---|---|
| `TWOBAR_MIXED_PORT` / `TWOBAR_CTRL_PORT` | 覆盖代理 / 控制端口（默认 7890 / 9090） |
| `TWOBAR_DATA_DIR` | 覆盖数据目录 |
| `TWOBAR_NO_SYSTEM_PROXY=1` | 不改系统代理 |
| `TWOBAR_PROXY_DRY_RUN=1` | 系统代理只走阶段与日志 |
| `TWOBAR_AUTOSTART=1` | 启动后自动拉起代理 |

---

## 已知限制

- 只编译 arm64（Apple Silicon），不支持 Intel。
- 回国模式与「分应用代理」互斥。
- 回国模式依赖域名 / IP 判定；极少数国内站点解析到海外 CDN 时可能被当作国外直连。
- 扩展插件只有入口占位，安装机制尚未实现。
- 订阅的编辑 / 删除暂未提供。
- 发布包为 ad-hoc 签名，其他 Mac 首次打开需要右键打开或去隔离。

## 免责声明

本项目仅供学习与个人网络管理使用。请遵守你所在国家/地区的法律法规以及所使用服务商的条款。
作者不对因使用本软件造成的任何后果负责。

## 许可证

[GPL-3.0](LICENSE)。内核 mihomo 与 GeoIP 数据的许可见 [THIRD-PARTY.md](THIRD-PARTY.md)。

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

## 贡献

Issue / PR 都欢迎。改规则生成或内核启停前，请先读 `docs/DEVELOPMENT.md`（或在 README 的「实现要点」里对照），
并跑一遍 `--selftest`；提交前不要包含 `Resources/mihomo`、`Resources/geoip.metadb` 以及含真实节点的订阅文件。
