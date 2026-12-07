#!/usr/bin/env bash
# 撤销 install.sh：从应用菜单移除 PasteFerry，停用后台同步与开机自启。
# 传入 --cli 时，改为卸载无桌面 CLI 客户端与常驻服务。
# 历史记录与配对关系保存在 ~/.local/share/pasteferry，不会删除；不再需要时手动删掉这个文件夹。
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)

case "${1:-}" in
    -h|--help)
        cat <<'EOF'
用法:
  ./uninstall.sh          移除桌面应用菜单项并停止后台服务
  ./uninstall.sh --cli    停止并移除无桌面 CLI 常驻服务与二进制
  ./uninstall.sh -h       显示此帮助信息
EOF
        exit 0
        ;;
    --cli)
        shift
        exec "$here/install-cli.sh" uninstall "$@"
        ;;
esac

data=${XDG_DATA_HOME:-$HOME/.local/share}
config=${XDG_CONFIG_HOME:-$HOME/.config}
"$here/pasteferry-cli" share-menu remove

pkill -u "$(id -u)" -x pasteferryd 2>/dev/null || true
rm -f "$config/autostart/pasteferry-daemon.desktop" \
      "$data/applications/com.pasteferry.app.desktop" \
      "$data/icons/hicolor/256x256/apps/com.pasteferry.app.png" \
      "$data/icons/hicolor/512x512/apps/com.pasteferry.app.png"
command -v update-desktop-database >/dev/null && update-desktop-database -q "$data/applications" || true
echo "已移除。现在可以删掉 PasteFerry 所在的文件夹。"
