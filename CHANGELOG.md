# 变更记录

本项目遵循 [Semantic Versioning](https://semver.org/lang/zh-CN/)。

## [1.3.1] - 2026-12-30

### 变更

- 界面文案去掉 omarchy 限定：标题/副标题/首页 Hero 改为通用的「Nix 软件包安装器 / 给你的 Linux 桌面装上想要的软件」，装完提示改为「应用菜单或终端」。
- README 明确「不绑定桌面环境」：任意带 Nix 的 Linux 桌面可运行，omarchy 只是可选的桌面集成层；补充非 omarchy 安装方式。
- 启动器在无 Chromium 时回退 `xdg-open` 打开默认浏览器。

## [1.3.0] - 2026-12-30

### 新增

- **任务队列面板**：连续点击多个「安装 / 卸载」时不再互相覆盖。面板列出所有排队中、进行中、已完成、失败的任务，
  点击任意任务可查看其步骤与实时日志；每个任务完成时独立弹出结果提示并自动刷新已安装列表。
- 关闭面板不再停止后台轮询（任务完成提示与已安装刷新照常进行）；刷新页面会自动接续服务端仍在排队 / 运行的任务。
- `GET /api/jobs` 增加 `created` 与步骤摘要（`name` / `state`）。

### 修复

- 快速连续点击两个安装按钮时，第二个任务覆盖第一个任务显示、第一个任务的进度与结果提示消失的问题。

## [1.2.1] - 2026-12-30

### 修复

- `deploy.sh` 重启服务改用 `ssh bash -s` heredoc 脚本执行：原单行 `ssh "... pkill -f ..."` 中 `pkill -f` 会匹配包含目标路径的远端 shell 命令行，误杀自身 ssh 会话，导致新服务没有启动。

## [1.2.0] - 2026-12-30

### 新增

- 从 [nexa-store](https://github.com/Foglio24/nexa-store) 的 `POPULAR` 知名应用清单与 [Ubuntu App Center](https://github.com/ubuntu/app-center) 的
  `featuredSnapNames` 中挑选 **57 个知名免费软件**，逐个在 nixpkgs 快照中校验 attr 存在并补充中文介绍：
  - 游戏：Lutris、Heroic、RetroArch、OpenTTD、Wesnoth、Luanti
  - 网络：Firefox、Thunderbird、Telegram Desktop、Signal、qBittorrent、Transmission、Remmina
  - 影音：OBS Studio、Shotcut、Audacity、Kodi、HandBrake、Rhythmbox
  - 图形图像：GIMP、Inkscape、Krita、Blender、darktable、Pinta、FreeCAD
  - 办公：LibreOffice、Calibre、Zotero、Joplin、KeePassXC、Foliate、PDF Arranger
  - 开发：VSCodium、Geany、Meld、Godot、Helix、Lite XL
  - 教育：GCompris、Stellarium、KStars、Klavaro、Gramps
  - 科学：KiCad、QGIS、Maxima、Spyder
  - 实用工具：Timeshift、GParted、btop、Alacritty、GNOME Tweaks
  - 系统：Mission Center、Resources、GNOME System Monitor、VirtualBox
- 目录总数达到 **99 个软件 / 10 个分类 / 8 个套装**。

## [1.1.0] - 2026-12-30

### 新增

- **分类体系对齐主流 Linux 应用商店**（参考 [nexa-store](https://github.com/Foglio24/nexa-store) 与 [Ubuntu App Center](https://github.com/ubuntu/app-center)）：
  由自定的 8 个分类改为 10 个标准分类（游戏 / 网络 / 影音 / 图形图像 / 办公 / 开发 / 教育 / 科学 / 实用工具 / 系统），与 freedesktop/AppStream
  菜单分类、Snap Store sections 的映射口径一致；条目与软件套装同步重新归类。
- 新增条目：Anki 记忆卡片、Tux Paint 儿童画板（教育）、GNU Octave 数值计算（科学），共 42 个软件 / 10 个分类 / 8 个套装。
- 前端新增 `graduation` / `flask` / `cpu` 图标与 10 类配色；`catalog.json` 的 `meta.taxonomy` 记录分类口径。

### 修复

- `build_catalog.py` 套装成员过滤改用条目 id（此前误用 attr，导致 `games-pack` 漏掉 `wine`）。

## [1.0.0] - 2026-12-24

首个公开版本，前身是 `ctyunos4_to_omarchy` 中的 `nix-app-store` 子项目，现独立为 `nix-quickappinstall`。

### 新增

- 本地 HTTP 服务（Python 3 标准库，仅监听 `127.0.0.1:7788`），提供
  `/api/health`、`/api/catalog`、`/api/installed`、`/api/jobs`、`/api/job/<id>`，
  以及 `POST /api/install`、`POST /api/remove`。
- 原生无构建前端 SPA：首页 / 分类 / 软件套装 / 已安装 / 搜索 / 详情弹窗 / 作业进度与日志，
  支持 `#tab=` `#cat=` `#item=` `#group=` hash 深链。
- 精选目录：39 个软件包、8 个分类、8 个软件套装，条目 attr 在本地 nixpkgs 快照中逐一校验。
- 安装 / 卸载异步作业队列：白名单 attr 校验、已安装跳过、priority 冲突自动 `--priority 6` 重试。
- omarchy 桌面集成：启动器（自动拉起本地服务 + Chromium 应用窗口）、`.desktop` 条目与图标。
- 文档：需求、设计、测试、路线图（`docs/`）。
- 目录校验脚本 `tools/validate_catalog.py`。

> AI生成
