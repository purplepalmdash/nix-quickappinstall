#!/usr/bin/env bash
# 帝国时代2：征服者 一键启动脚本
# 用法：~/Games/aoe2/run_aoe2.sh [游戏参数]
# 前提：游戏文件已解压到 ~/Games/aoe2/cd/（见 docs/AOE2_CONQUERORS.md）
set -uo pipefail
DIR="${1:-$HOME/Games/aoe2}"
GAME="$DIR/cd/game/age2_x1/age2_x1.exe"
export WINEPREFIX="$DIR"
export WINEDEBUG=-all
export HOME="$HOME"
if [ ! -d "$WINEPREFIX/drive_c/windows" ]; then
  echo "[aoe2] 初始化 Wine 前缀（首次较慢）…"
  wineboot --init || true
fi
if [ ! -f "$GAME" ]; then
  echo "[aoe2] 未找到 $GAME。请先解压游戏到 ~/Games/aoe2/cd/（见 ~/Games/aoe2/README.md）。"
  exit 1
fi
echo "[aoe2] 启动：$GAME"
exec wine "$GAME" "${@:2}"
