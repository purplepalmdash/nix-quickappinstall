#!/usr/bin/env bash
# 帝国时代2：征服者 一键启动脚本
# 用法：~/Games/aoe2/run_aoe2.sh [游戏参数]
# 前提：游戏文件已解压到 ~/Games/aoe2/cd/，ISO 为 ~/Games/aoe2/aoe2.iso
# 说明：游戏从光盘镜像（D:）读取数据，需把 ISO 挂载到 /mnt/aoe2iso 并映射 D:
set -uo pipefail
DIR="${1:-$HOME/Games/aoe2}"
GAME="$DIR/cd/game/age2_x1/age2_x1.exe"
ISO="$DIR/aoe2.iso"
export WINEPREFIX="$DIR"
export WINEDEBUG=-all
export HOME="$HOME"
# 1) 挂载光盘镜像（若未挂载）
if [ ! -d /mnt/aoe2iso/game/age2_x1 ]; then
  sudo -n mkdir -p /mnt/aoe2iso 2>/dev/null || true
  sudo -n mount -o loop,ro "$ISO" /mnt/aoe2iso 2>/dev/null || \
    echo "[aoe2] 挂载 ISO 失败，请手动：sudo mount -o loop,ro $ISO /mnt/aoe2iso"
fi
# 2) 映射 D: 到挂载点
mkdir -p "$DIR/dosdevices"
ln -sfn /mnt/aoe2iso "$DIR/dosdevices/d"
# 3) 初始化 Wine 前缀（首次请在桌面会话运行）
if [ ! -f "$WINEPREFIX/system.reg" ]; then
  echo "[aoe2] 初始化 Wine 前缀（首次较慢，最多 5 分钟，请在桌面会话运行）…"
  timeout 300 wineboot --init || true
fi
if [ ! -f "$GAME" ]; then
  echo "[aoe2] 未找到 $GAME。请先解压游戏到 ~/Games/aoe2/cd/。"
  exit 1
fi
echo "[aoe2] 启动：$GAME"
exec wine "$GAME" "${@:2}"
