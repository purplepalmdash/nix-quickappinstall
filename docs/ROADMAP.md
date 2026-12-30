# Nix 快装 · 长期开发规划（Roadmap）

版本：v1.0（2026-12-24）｜ 项目：nix-quickappinstall
最新基线：v1.0.0 首个公开版本

## 0. 现状盘点

- 功能：42 精选包 / 10 分类 / 8 软件套装（分类对齐 freedesktop/AppStream 与 Snap Store sections，参考 nexa-store / Ubuntu App Center）；搜索、分类、套装、已安装、详情弹窗、安装/卸载作业进度与日志、hash 深链（`#tab=` `#cat=` `#item=` `#group=`）。
- 架构：Chromium app 窗口 → Python 标准库本地服务 `127.0.0.1:7788` → `nix profile`（用户级）→ 本地 nixpkgs 快照 + TUNA 缓存；零第三方依赖。
- 集成：`stages/40-config.sh` 安装到 `/opt/omarchy/nix-quickappinstall` + `/opt/omarchy/bin/nix-quickappinstall`；`nix-quickappinstall.desktop` + 图标随应用网格注册。
- 测试：T00–T14 全 PASS（API、真实安装/卸载闭环、无头 Chromium 截图、DOM 断言、启动器单实例、真实桌面窗口）。
- 文档：`docs/REQUIREMENTS.md`、`docs/DESIGN.md`、`docs/TESTING.md`、`CHANGELOG.md`。

## 1. 版本路线

### v1.1 打磨期（1–2 周）— 稳定性与日常体验

| 优先级 | 事项 | 说明 | 验收 |
|---|---|---|---|
| P0 | 安装作业可取消 / 超时提示 | 大包（如 supertuxkart）首装依赖缓存，需能看到耗时与取消；服务端取消当前子进程并标记 cancelled | UI 有取消按钮；作业结束后 profile 状态一致 |
| P0 | 失败诊断与重试按钮 | 失败步骤可一键重试该步骤；日志持久化到 `~/.local/state/nix-quickappinstall/jobs.jsonl`（最近 50 条） | 失败重试成功；日志重启后仍在 |
| P0 | 目录热更新 | `catalog.json` mtime 变化时自动重载（或 `/api/catalog/reload`），不必重启服务 | 改 catalog 后刷新页面即见 |
| P1 | 套装部分卸载 | 套装详情中可取消勾选成员、卸载选中的已装成员 | 被选成员卸载，其余保留 |
| P1 | 目录校验脚本 | `tools/validate_catalog.py`：必填字段、唯一 attr、套装成员存在、版本非空；接入 CI | 缺字段/坏 attr 即失败 |
| P1 | 桌面入口体验 | 窗口标题/图标完善；服务启动失败时给出可见提示；重复点击复用现有窗口 | 二次点击不产生重复窗口 |
| P2 | 搜索增强 | 拼音首字母（如 `dy` → 影音）与别名关键词；搜索高亮 | 常见缩写可命中 |
| P2 | 更新检测 | 基于 nix profile list 与快照版本对比，显示“可更新/已最新”（快照固定时提示来源已是最新） | 已安装页显示状态 |

### v1.5 内容化（1–2 月）— 从“42 个精选”到“像样的软件市场”

- **全量索引**：基于 nix-index / nix search 生成离线索引（或按需按分类预抓取），支持显示任意 nixpkgs attr 的名称/描述/版本；搜索结果分页/虚拟滚动，控制内存与首屏时间。
- **图文内容**：条目增加 1–3 张真实截图（截图缓存放 `~/.local/share/nix-quickappinstall/cache/` 或随 release 包分发）、应用图标自动匹配、许可证标签、主页链接。
- **国际化**：zh-CN / en 切换（文案抽 `i18n` JSON），跟随 omarchy 语言设置。
- **个性化**：最近安装、常用排序、收藏；可导出/导入“我的套装” JSON。
- **体验**：空状态、骨架屏、键盘导航（Tab/Enter/Esc）、触控板友好滚动。

### v2.0 平台化（1 季度）— 声明式与多用户

- **声明式导出**：一键生成 home-manager `home.packages = [ pkgs.vlc ... ]` 片段、flake 片段、以及纯 `nix profile` 清单 JSON，用于新机恢复。
- **系统级/多用户**：polkit 授权下的系统级 profile 或按用户安装选择；管理员可预装基线套件（适用于企业/教室镜像）。
- **私有源插件**：支持内部 nixpkgs 镜像/私有 flake 源的目录，目录来源外置为 JSON（schema 化）。
- **迁移与备份**：导出已装清单 JSON → 新机商店一键重放安装。
- **性能与安全**：CSP、请求限速、审计日志；服务可配置绑定/端口；大目录懒加载。

## 2. 工程与协作机制

| 维度 | 做法 |
|---|---|
| 代码结构 | `app/`（server.py + catalog + web）、`launcher/`、`icons/`、`tools/`、`docs/`；桌面集成只通过 `launcher/`、`icons/` 与 `deploy.sh` 完成 |
| 需求来源 | GitHub Issue（模板：现象/根因/方案/验收）；每个 issue 对应一个分支 + 明确 commit，commit message 带 `Fixes #N` 自动关单 |
| 分支/版本 | `main` + feature 分支；SemVer（v1.1.0…）+ `CHANGELOG.md`（随版本同步 `docs/`） |
| 测试 | 每次改动：语法（py_compile/ast、node --check、bash -n）、目录校验、API 冒烟、真实 `nix profile` 安装/卸载闭环（小包 cowsay）、无头 Chromium 截图 + DOM 断言；发布前跑完整 T00–T14 |
| CI | 当前 GitHub Actions 覆盖语法检查（Python/JS/shell）、目录校验、mock nix 的 API 冒烟；v1.1 起补 UI 测试（Playwright 无头截图对比，失败留截图 artifact） |
| 发布/交付 | 每次发版：更新 `CHANGELOG.md` 并打 tag；下游部署按 `launcher/`、`icons/`、`deploy.sh` 同步 |
| 兼容性回归 | 每季度与 omarchy 版本升级对齐：启动器（omarchy-launch-webapp）、图标注册路径、chrome flags、`nix profile` 命令兼容性 |
| 指标 | 安装成功率 ≥95%；首页可交互 ≤300ms；API p95 <50ms；目录校验 0 missing；测试用例覆盖安装/卸载/套装/异常四类路径 |

## 3. 节奏

- **每周**：清理 issue、看一次失败日志（jobs/服务日志）、回复反馈；
- **双周**：小版本（v1.1.x）——每次 1–3 个 issue 合并；
- **每月**：里程碑复盘（功能 + 指标 + 文档同步）；
- **每季度**：与 omarchy 上游 / CTyunOS 交付包做一次兼容性全量回归。

## 4. 下一批立刻可做的 issue 清单（建议顺序）

1. `feat(store): cancellable install jobs + persisted job history`（P0，约 0.5d）
2. `feat(store): hot-reload catalog.json on file change`（P0，约 0.25d）
3. `feat(store): partial bundle uninstall (selected members)`（P1，约 0.5d）
4. `test(store): catalog validator + GitHub Actions CI`（P1，约 0.5d）
5. `feat(store): pinyin initial search + highlight`（P2，约 0.5d）
6. `feat(store): update detection view`（P2，约 0.5d）
7. `feat(store): i18n zh-CN/en`（v1.5 起步，约 1d）
8. `feat(store): full nixpkgs offline index`（v1.5 核心，约 3–5d）

> AI生成
