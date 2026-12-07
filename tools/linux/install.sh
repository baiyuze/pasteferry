#!/usr/bin/env bash
# 把解压出来的 PasteFerry 加进当前用户的应用菜单（不需要 root）。
# 无桌面环境或传入 --cli 时，改为安装纯命令行客户端与后台服务。
#
#   ./install.sh          安装桌面应用菜单项（无桌面环境自动切换为 --cli）
#   ./install.sh --cli    仅安装无桌面命令行客户端（pasteferryd + pasteferry-cli）
#   ./install.sh -h       查看帮助
#
# 桌面版程序留在原地运行：之后挪了这个文件夹，重新运行一次即可。卸载运行 ./uninstall.sh。
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)

case "${1:-}" in
    -h|--help)
        cat <<'EOF'
用法:
  ./install.sh                  将桌面版 PasteFerry 加入当前用户的应用菜单
  ./install.sh --cli [选项]     安装无桌面（纯 CLI）客户端与常驻后台服务
  ./install.sh -h | --help      显示此帮助信息
EOF
        exit 0
        ;;
    --cli)
        shift
        exec "$here/install-cli.sh" "$@"
        ;;
esac

if [[ -z ${DISPLAY:-} && -z ${WAYLAND_DISPLAY:-} && ! -d /usr/share/xsessions && ! -d /usr/share/wayland-sessions && -x "$here/install-cli.sh" ]]; then
    echo "未检测到图形桌面环境，自动切换为无桌面 CLI 客户端安装模式…"
    exec "$here/install-cli.sh" "$@"
fi

data=${XDG_DATA_HOME:-$HOME/.local/share}

mkdir -p "$data/applications" "$data/icons/hicolor/256x256/apps" "$data/icons/hicolor/512x512/apps"
# Exec 里的路径按 Desktop Entry 规范放在引号里，允许文件夹名带空格
sed "s#@EXEC@#\"$here/pasteferry\"#" "$here/share/com.pasteferry.app.desktop" > "$data/applications/com.pasteferry.app.desktop"
cp "$here/share/com.pasteferry.app-256.png" "$data/icons/hicolor/256x256/apps/com.pasteferry.app.png"
cp "$here/share/com.pasteferry.app-512.png" "$data/icons/hicolor/512x512/apps/com.pasteferry.app.png"
command -v update-desktop-database >/dev/null && update-desktop-database -q "$data/applications" || true
command -v gtk-update-icon-cache >/dev/null && gtk-update-icon-cache -q -t "$data/icons/hicolor" || true
"$here/pasteferry-cli" share-menu install

echo "已把 PasteFerry 加进应用菜单。也可以直接运行：$here/pasteferry"
