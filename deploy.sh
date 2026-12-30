#!/usr/bin/env bash
# 部署 Nix 快装（nix-quickappinstall）到远端 Linux 目标机（通过 SSH）。
# 用法：HOST=user@host bash deploy.sh
# 前提：目标机是当前 SSH 用户对应的桌面环境，已安装 python3 与 nix，且 nixpkgs 快照位于 /opt/nixpkgs-src。
set -euo pipefail
HOST="${HOST:-}"
if [ -z "$HOST" ]; then
  echo "用法：HOST=user@host bash deploy.sh" >&2
  exit 1
fi
HERE="$(cd "$(dirname "$0")" && pwd)"
TMP=/tmp/nix-quickappinstall-deploy
echo "[1/4] 打包并上传"
tar czf /tmp/nix-quickappinstall.tgz -C "$HERE" app launcher icons
scp -q /tmp/nix-quickappinstall.tgz "$HOST:/tmp/"
ssh "$HOST" "rm -rf $TMP && mkdir -p $TMP && tar xzf /tmp/nix-quickappinstall.tgz -C $TMP"
echo "[2/4] 生成 catalog.json（nix eval 版本号，约 1-2 分钟）"
ssh "$HOST" "cd $TMP/app && /usr/bin/python3 build_catalog.py | tail -3"
echo "[3/4] 安装到 /opt/omarchy 与用户目录"
ssh "$HOST" 'B=/tmp/nix-quickappinstall-deploy; sudo -n rm -rf /opt/omarchy/nix-quickappinstall; sudo -n cp -a $B/app /opt/omarchy/nix-quickappinstall; sudo -n rm -rf /opt/omarchy/nix-quickappinstall/__pycache__; sudo -n chmod -R a+rX /opt/omarchy/nix-quickappinstall; sudo -n install -m 0755 $B/launcher/nix-quickappinstall /opt/omarchy/bin/nix-quickappinstall; install -m 0644 $B/launcher/nix-quickappinstall.desktop ~/.local/share/applications/nix-quickappinstall.desktop; for p in 48:48x48 256:256x256 512:512x512; do s=${p%%:*}; d=${p##*:}; mkdir -p ~/.local/share/icons/hicolor/$d/apps; cp -f $B/icons/nix-quickappinstall-$s.png ~/.local/share/icons/hicolor/$d/apps/nix-quickappinstall.png; done'
echo "[4/4] 重启本地服务（如已运行）"
ssh "$HOST" 'bash -s' <<'REMOTE'
pkill -f "[n]ix-quickappinstall/server.py" 2>/dev/null || true
sleep 0.5
setsid nohup /usr/bin/python3 /opt/omarchy/nix-quickappinstall/server.py --port 7788 >/tmp/nix-quickappinstall.log 2>&1 </dev/null &
disown 2>/dev/null || true
sleep 1.5
curl -s -m 3 http://127.0.0.1:7788/api/health
echo
REMOTE
echo "完成。打开方式：应用网格 → Nix 快装，或运行 /opt/omarchy/bin/nix-quickappinstall"
