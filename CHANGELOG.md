# 变更记录

本项目遵循 [Semantic Versioning](https://semver.org/lang/zh-CN/)。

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
