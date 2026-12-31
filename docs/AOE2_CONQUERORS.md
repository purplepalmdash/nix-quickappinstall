# 在 Linux 桌面上运行《帝国时代 II：征服者》（Age of Empires II: The Conquerors）

> 目标机器：CTyunOS 4（x86_64）+ omarchy / Hyprland，用户级 Nix profile。
> 说明：本文记录用 **Lutris + Wine** 在 Linux 上运行 2000 年经典游戏《帝国时代 2：征服者》的完整过程、
> 已知问题与排错。**不包含游戏安装包本身**（版权与网络限制），需要自行从官方或合法镜像获取。

## 0. 游戏文件：CD 镜像直接安装（本仓库实际采用）

用户提供的是 GOG 版 **CD 镜像**（7z 包，含 `.bin`/`.cue`），而非在线安装器。实际流程：

```bash
# 1) 解压 7z（本机）
7z x 'Age of Empires II - The Conquerors Expansion (Europe).7z'

# 2) .bin/.cue 是 MODE1/2352 光盘镜像，用 bchunk 拆出数据轨
#    （bchunk 默认按 2048 字节 MODE1/2042 处理，对 2352 镜像会错位，
#     因此仓库附带 examples/aoe2/bin_to_iso.py 直接按 2352 扇区取 2048 数据区生成 ISO）
bchunk/ python3 examples/aoe2/bin_to_iso.py aoe2.bin aoe2.iso

# 3) 挂载 ISO（游戏从 D: 光盘读取数据，**必须保持挂载**，仅复制到 cd/ 不够）
sudo mkdir -p /mnt/aoe2iso
sudo mount -o loop,ro aoe2.iso /mnt/aoe2iso
mkdir -p ~/Games/aoe2/cd
cp -r /mnt/aoe2iso/. ~/Games/aoe2/cd/    # 备份副本；游戏实际从挂载的 D: 读

# 4) 启动（launcher 会自动挂载 ISO 并把 D: 指向 /mnt/aoe2iso）
~/Games/aoe2/run_aoe2.sh
```

ISO 根目录含 `game/age2_x1/age22_x1.exe`、`aocsetup.exe`、`goodies/`（语言包）等，
无需在线安装器；游戏直接读本地目录。

## TL;DR（实测结论）

这张零售盘带 **SafeDisc** 光盘保护（见下方「SafeDisc」专条），**Wine 无法通过校验**：
游戏加载 DLL 后即弹「Cannot locate the CD-ROM」并退出，挂载 ISO / 映射 D: / 复制目录都无效。
要可玩，需用 **GOG 无 DRM 版**（推荐）或自行应用 no-CD 补丁。

```bash
# 1) 环境（已完成则跳过）
nix profile add --impure --accept-flake-config --priority 6 \
  path:/opt/nixpkgs-src#lutris     # 需要 allowUnfree（Steam 依赖）

# 2) 放安装包
mkdir -p ~/Games/aoe2 && cp AoE2ConquerorsSETUP.exe ~/Games/aoe2/

# 3) 安装
cd ~/Games/aoe2 && wine AoE2ConquerorsSETUP.exe

# 4) 启动
~/Games/aoe2/run_aoe2.sh        # 或 lutris aoe2-conquerors
```

---

## 1. 环境准备

依赖：`lutris`、`wine`（wow64）、图形会话、`pgrep`（`procps`）与 D-Bus 会话总线。

```bash
# Lutris 依赖 Steam（unfree），需先允许非自由包
mkdir -p ~/.config/nixpkgs
echo '{ allowUnfree = true; }' > ~/.config/nixpkgs/config.nix

# 安装 Lutris（--impure 让 NIXPKGS_ALLOW_UNFREE 生效）
NIXPKGS_ALLOW_UNFREE=1 nix profile add --impure --accept-flake-config \
  --priority 6 path:/opt/nixpkgs-src#lutris

# Wine（若已有 wineWow64Packages.stable 可跳过）
nix profile add --accept-flake-config --priority 6 \
  path:/opt/nixpkgs-src#wineWow64Packages.stable
```

验证：

```bash
lutris --version        # Lutris 0.5.23
wine --version          # wine-11.0
command -v lutris wine
```

> CTyunOS 的 `secure_path` 不含 `~/.nix-profile/bin`，SSH 非登录 shell 需手动加：
> `export PATH=$HOME/.nix-profile/bin:$PATH`。

 Lutris 需要图形会话与 D-Bus；在 omarchy 桌面里直接运行即可；纯 SSH 下 Lutris 会报
 `pgrep not found` / 无法启动 D-Bus，属正常（它要连桌面会话）。

## 2. 获取游戏安装包

《帝国时代 2：征服者》是 2000 年的老游戏，官方渠道：

- **GOG**：`Age of Empires II: The Conquerors`（含基础版，需 GOG 账号，下载安装器 `setup_aoe2.exe` / `AoE2ConquerorsSETUP.exe`）。
- **Steam**：`Age of Empires II: Definitive Edition`（**注意**：这是重制版，不是经典征服者；本文针对经典版）。
- 社区镜像：archive.org 上的 `AoE2ConquerorsSETUP.exe`（约 500MB）。

> **本机实测**：目标机与开发机的 IPv4/IPv6 均无法访问 `archive.org`（连接超时），
> 但 `github.com`、国内站点可达。因此安装包需要在能访问外网/GOG 的机器上下载后，
> 通过 `scp` 传到目标机 `~/Games/aoe2/AoE2ConquerorsSETUP.exe`。

## 3. 安装

### 方式 A：Lutris（推荐）

仓库附带 Lutris 游戏条目 [`examples/aoe2/aoe2-conquerors.yml`](examples/aoe2/aoe2-conquerors.yml)：

```bash
mkdir -p ~/.config/lutris/games
cp examples/aoe2/aoe2-conquerors.yml ~/.config/lutris/games/
lutris aoe2-conquerors      # 首次会创建前缀并运行安装器
```

条目把安装器 `AoE2ConquerorsSETUP.exe` 放进 `~/Games/aoe2` 前缀，安装完成后游戏可执行文件为
`Age2_x1.exe`（路径 `Z:\home\test\Games\aoe2\Age2_x1.exe`）。

### 方式 B：手动 Wine 安装

```bash
export WINEPREFIX=$HOME/Games/aoe2
wineboot --init                 # 首次初始化前缀（较慢）
cd $WINEPREFIX
wine AoE2ConquerorsSETUP.exe    # 按安装器提示安装到 C:\Age2
```

安装完成后，游戏目录通常为 `~/Games/aoe2/drive_c/Age2/`，可执行文件 `Age2_x1.exe`。
若安装器把文件装到别处，把 `run_aoe2.sh` 与 Lutris 条目的 `exe` 路径改到实际位置即可。

> **Wine 前缀初始化必须在桌面会话里跑**：`wineboot --init` 会启动 Windows 服务（RpcSs 等），
> 在纯 SSH / 无头 Xvfb 环境会因缺少 D-Bus 会话总线而**卡住**（不报错、一直不返回），
> 导致前缀写不完整、之后游戏报 `could not load kernel32.dll`。
> 在 omarchy 桌面上运行 `~/Games/aoe2/run_aoe2.sh` 首次约 2–5 分钟即可完成；之后秒启。

## 4. 启动

仓库附带启动脚本 [`examples/aoe2/run_aoe2.sh`](examples/aoe2/run_aoe2.sh)：

```bash
cp examples/aoe2/run_aoe2.sh ~/Games/aoe2/ && chmod +x ~/Games/aoe2/run_aoe2.sh
~/Games/aoe2/run_aoe2.sh
```

脚本逻辑：
- `WINEPREFIX=~/Games/aoe2`、`WINEDEBUG=-all`；
- 前缀不存在则 `wineboot --init`；
- 找到 `Age2_x1.exe` 就 `wine` 启动，否则提示先安装。

也可在 Lutris 图形界面里点“播放”。

## 5. 已知问题与修复

经典征服者是 2000 年的 DirectX 7/8 游戏，在 Wine 下常见问题：

| 现象 | 原因 | 处理 |
|---|---|---|
| 启动即退出 / “Unsupported CPU” | 游戏 CPU 检测拒绝现代 CPU | 用社区 CPU patch，或改用带 `-no-check` 的启动方式；也可用 Proton/Wine-Staging 的 `ddraw` 补丁 |
| 启动一闪而退 / `Cannot locate the CD-ROM` | **SafeDisc 光盘保护**：`age2_x1.exe` 含 `SafeDisc` / `SAFEDISC_ERROR` / `Secdrv`，读盘校验失败即退出；Wine 无法模拟 SafeDisc 底层读盘 | 见下方「SafeDisc」专条；换目录/换驱动均无效 |
| 黑屏 / 渲染异常 | `ddraw.dll`、`d3d8.dll` 未覆盖 | `winecfg` → 库，把 `ddraw`、`d3d8` 设为 `native`；安装 `d3d8to9`（把 D3D8 转到 D3D9） |
| 花屏/错位 | 旧 DirectDraw 兼容 | 窗口模式（游戏内 Options → Screen → Window）更稳 |
| 中文/字体乱码 | 缺中文字体 | `nix profile add ... #font-liberation` 或安装 `cjkfonts`；游戏内语言先选 English |
| 无声音 | DirectSound/OSS | 确认 `~/.config/pulse` 或 pipewire 正常；`winecfg` 音频选 ALSA/Pulse |
| 安装器不运行 | Wine 版本过新 | 用 Wine 7.x/8.x 系列（Lutris 可选用其内置 runner） |

建议从社区 Lutris 脚本参考成熟配置；本仓库条目是最小可用版本，遇到渲染问题优先加 `d3d8to9`
与 `ddraw=d3d8` 覆盖。

### SafeDisc（重要）

本仓库实测的这张盘是**零售版 CD 镜像**（含 SafeDisc 保护：`age2_x1.exe` 内有 `SafeDisc`、
`SAFEDISC_ERROR_%08lx`、`Secdrv`，并弹「Cannot locate the CD-ROM / 请插入正确的 CD-ROM」）。
**Wine 不支持 SafeDisc 的底层读盘校验**，所以即便把 ISO 挂成 D:，游戏也会校验失败、一闪而退。
这不是挂载或前缀问题，换目录 / 换驱动都没用。

可行路线（任选其一）：

1. **改用 GOG 无 DRM 版安装器**（推荐）：GOG 版不含 SafeDisc，装好后 `run_aoe2.sh` 即可运行。
   本文第 2 节的 GOG 渠道就是为此。
2. **自行寻找并应用 no-CD 补丁**：绕过 SafeDisc 校验（补丁需自行获取，本仓库不提供）。
3. Lutris / PlayOnLinux 的旧版 Wine 曾带 SafeDisc 兼容层，但已不稳定，不推荐。

## 6. 验证与排错

```bash
# 前缀是否建好
ls ~/Games/aoe2/drive_c/windows
# 游戏可执行文件是否存在
ls ~/Games/aoe2/drive_c/Age2/Age2_x1.exe ~/Games/aoe2/Age2_x1.exe 2>/dev/null
# 手动启动看报错
WINEPREFIX=~/Games/aoe2 WINEDEBUG=+seh wine ~/Games/aoe2/drive_c/Age2/Age2_x1.exe
# Wine 日志
tail -50 ~/.wine-prefix-logs/aoe2.log 2>/dev/null
```

无头环境（SSH）可用 Xvfb 截图验证：

```bash
Xvfb :99 -screen 0 1920x1080x24 &
DISPLAY=:99 WINEPREFIX=~/Games/aoe2 wine ~/Games/aoe2/drive_c/Age2/Age2_x1.exe &
sleep 20 && grim -g "$(slurp -d /dev/stdin <<< '0 0 1920 1080' >/dev/null; echo)" /tmp/aoe2.png
```

## 7. 卸载 / 回滚

```bash
nix profile remove lutris                 # 移除 Lutris（wine 保留）
rm -rf ~/Games/aoe2                     # 删除游戏与前缀
rm -f ~/.config/lutris/games/aoe2-conquerors.yml
```

## 附：文件清单

- `examples/aoe2/run_aoe2.sh`：一键启动脚本（目标机已部署到 `~/Games/aoe2/run_aoe2.sh`）。
- `examples/aoe2/aoe2-conquerors.yml`：Lutris 游戏条目（目标机已部署到 `~/.config/lutris/games/`）。
- 目标机：`~/Games/aoe2/README.md` 有速查说明。
