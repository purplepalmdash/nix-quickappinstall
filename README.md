# Nix 快装（nix-quickappinstall）

面向不熟悉命令行的 Linux 桌面用户的图形化 Nix 软件中心：图文卡片、分类、搜索、**软件套装**，
点一下「安装」把包装进当前用户的 Nix profile，点一下「卸载」即可移除。
零第三方依赖、离线优先、默认中文。**不绑定桌面环境**：任何带 Nix 与图形界面的 Linux 桌面都能运行（本地 Web 应用，浏览器打开即可），在 omarchy / CTyunOS 上额外提供开箱即用的桌面入口与图标。

![首页](screenshots/home.jpg)

## 特性

- 首页 + 分类 + 软件套装 + 已安装 + 搜索 + 详情弹窗；`#tab=` `#cat=` `#item=` `#group=` 深链
- 精选目录：99 个软件 / 10 个分类 / 8 个套装，所有 attr 在 nixpkgs 快照中逐一校验存在（知名应用清单参考 nexa-store 的 POPULAR 列表与 Ubuntu App Center 的 featuredSnapNames）
- 安装 / 卸载异步作业：后端 FIFO 串行队列，前端任务队列面板列出所有排队 / 进行中 / 已完成任务（可切换查看各自步骤与日志），连续点击不会互相覆盖；完成时逐个提示；已安装自动跳过；priority 冲突自动 `--priority 6` 重试
- 只监听 `127.0.0.1:7788`；只允许目录白名单 attr；无需 root；子进程 `shell=False`
- 后端仅用系统 `python3` 标准库，前端为原生 HTML/CSS/JS，无构建步骤、无外网请求

## 分类体系

分类参考了 [nexa-store](https://github.com/Foglio24/nexa-store) 与 [Ubuntu App Center](https://github.com/ubuntu/app-center) 的做法：
两者都把桌面应用归到一套固定的一级分类（freedesktop / AppStream 菜单分类、Snap Store sections、AppImageHub 分类映射到同一组），方便不同来源的软件用同一套浏览入口。

本项目采用同样的 **10 个标准分类**（顺序与 nexa-store 一致）：

| 分类 | id | 覆盖内容 |
|---|---|---|
| 游戏 | `games` | 动作、策略、解谜与模拟游戏 |
| 网络 | `internet` | 浏览器、通讯、邮件与下载 |
| 影音 | `audio-video` | 音乐、视频播放、录制与剪辑 |
| 图形图像 | `graphics` | 绘图、图片处理、3D 与查看器 |
| 办公 | `office` | 文档、表格、日程与财务 |
| 开发 | `development` | 编辑器、IDE 与开发工具 |
| 教育 | `education` | 语言、学科学习与儿童教育 |
| 科学 | `science` | 数学、天文、电子与数据分析 |
| 实用工具 | `utilities` | 日常小工具、文件与终端 |
| 系统 | `system` | 系统监控、安全与设置 |

![分类页](screenshots/categories.jpg)

## 快速开始

依赖：`python3`（3.9+）、Nix（`nix profile` 可用）、本地 nixpkgs 快照（默认 `/opt/nixpkgs-src`）。

```bash
# 直接启动服务（默认监听 127.0.0.1:7788）
/usr/bin/python3 app/server.py

# 浏览器打开
xdg-open http://127.0.0.1:7788/
```

如果 `app/catalog.json` 缺失或需要刷新版本号，在有 nixpkgs 快照的机器上执行：

```bash
python3 app/build_catalog.py
```

## 桌面集成

桌面集成是可选的一层：核心只是 `python3 server.py` + 浏览器。仓库的 `launcher/`、`icons/` 在 omarchy 下按以下约定部署：

| 文件 | 安装位置 |
|---|---|
| `app/` | `/opt/omarchy/nix-quickappinstall/` |
| `launcher/nix-quickappinstall` | `/opt/omarchy/bin/nix-quickappinstall` |
| `launcher/nix-quickappinstall.desktop` | `~/.local/share/applications/nix-quickappinstall.desktop` |
| `icons/nix-quickappinstall-<size>.png` | `~/.local/share/icons/hicolor/<size>x<size>/apps/nix-quickappinstall.png` |

之后应用网格会出现 **Nix 快装** 入口：启动器会检查本地服务，未运行则拉起，并用 Chromium 应用窗口打开。

也可以使用 `deploy.sh` 部署到远端机器（通过 SSH）：

```bash
HOST=user@host bash deploy.sh
```

脚本会把 `app/`、`launcher/`、`icons/` 打包上传，生成 `catalog.json`，安装到 `/opt/omarchy` 与用户目录，并重启本地服务。

非 omarchy 桌面：把 `app/` 放到任意目录（如 `~/.local/share/nix-quickappinstall`），启动 `python3 <目录>/server.py`，浏览器打开 `http://127.0.0.1:7788/` 即可；启动器会依次尝试 `omarchy-launch-webapp` → Chromium `--app` → `xdg-open`（也可用 `NIX_QUICKAPPINSTALL_DIR` 指定目录）。

## 环境变量

| 变量 | 默认值 | 说明 |
|---|---|---|
| `NIX_QUICKAPPINSTALL_PORT` | `7788` | 服务监听端口（仅 127.0.0.1） |
| `NIX_QUICKAPPINSTALL_DIR` | `/opt/omarchy/nix-quickappinstall` | 启动器使用的应用目录 |
| `NIX_QUICKAPPINSTALL_NIX` | `/nix/var/nix/profiles/default/bin/nix` | nix 可执行文件路径 |
| `NIX_QUICKAPPINSTALL_SNAPSHOT` | `/opt/nixpkgs-src` | 本地 nixpkgs 快照路径 |
| `NIX_QUICKAPPINSTALL_HOME` | 当前用户 home | 传给 nix 的 `HOME`（决定用户级 profile） |

## API 概览

| 方法 | 路径 | 说明 |
|---|---|---|
| GET | `/api/health` | 健康检查 |
| GET | `/api/catalog` | 目录（分类 / 条目 / 套装 / 快照元信息） |
| GET | `/api/installed` | 当前用户级 profile 中与目录匹配的已装集合 |
| GET | `/api/jobs` | 最近作业列表（含状态、创建时间与步骤摘要） |
| GET | `/api/job/<id>` | 单个作业的步骤与日志 |
| POST | `/api/install` | `{"attrs": ["vlc", ...]}`（必须 ∈ 目录白名单） |
| POST | `/api/remove` | `{"attrs": ["vlc", ...]}` |

## 目录结构

```
app/
  server.py              # 本地 HTTP 服务（标准库）
  build_catalog.py       # 生成 catalog.json（nix eval 版本号）
  catalog_src.json       # 目录源（人工维护）
  catalog.json           # 构建产物
  web/                   # 原生 SPA（index.html / style.css / app.js / icon.svg）
launcher/                # 启动器与 .desktop
icons/                   # 桌面图标 PNG（48/128/256/512）
tools/
  make_icon.cjs          # 由 icon.svg 生成 PNG（sharp）
  validate_catalog.py    # 目录校验
docs/                    # 需求 / 设计 / 测试 / 路线图
screenshots/             # 界面截图
deploy.sh                # 通过 SSH 部署到目标机
```

## 文档

- [docs/REQUIREMENTS.md](docs/REQUIREMENTS.md) — 需求
- [docs/DESIGN.md](docs/DESIGN.md) — 调研与设计
- [docs/TESTING.md](docs/TESTING.md) — 测试用例与结果
- [docs/ROADMAP.md](docs/ROADMAP.md) — 路线图
- [docs/AOE2_CONQUERORS.md](docs/AOE2_CONQUERORS.md) — 在 Linux 上运行《帝国时代2：征服者》指南（Lutris + Wine）
- [CHANGELOG.md](CHANGELOG.md) — 变更记录

## 许可

[MIT](LICENSE)

> AI生成
