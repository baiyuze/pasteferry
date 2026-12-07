#!/usr/bin/env bash
# 在无桌面 Linux 上安装或卸载 PasteFerry 命令行客户端（pasteferryd + pasteferry-cli）。
#
#   ./install.sh                    安装到当前用户目录（~/.local/bin）并启动常驻服务
#   sudo ./install.sh               安装到 /usr/local/bin 并注册系统级 systemd 服务
#   sudo ./install.sh --user NAME   以指定用户身份运行系统级 systemd 服务
#   ./install.sh uninstall          停止服务并移除二进制（保留配对与数据目录）
#   ./install.sh -h | --help        显示帮助信息
set -euo pipefail

[[ ${LC_ALL:-${LC_MESSAGES:-${LANG:-}}} == zh* ]] && ZH=1 || ZH=
say() { if [[ $ZH ]]; then echo "$1"; else echo "$2"; fi; }

usage() {
    if [[ $ZH ]]; then
        cat <<'EOF'
用法:
  ./install.sh [--user 用户名]     安装 PasteFerry 无桌面命令行客户端并启动后台服务
  ./install.sh uninstall           停止后台服务并卸载程序（保留配对关系与数据目录）
  ./install.sh -h | --help         显示此帮助信息

说明:
  • 以普通用户运行时，程序装入 ~/.local/bin，优先注册 systemd 用户服务。
  • 以 root / sudo 运行时，程序装入 /usr/local/bin，注册系统级 systemd 服务
    （通过 sudo 运行时默认以发起 sudo 的普通用户身份运行，也可用 --user 指定）。
EOF
    else
        cat <<'EOF'
Usage:
  ./install.sh [--user USER]       Install PasteFerry headless CLI client and start daemon
  ./install.sh uninstall           Stop daemon service and remove binaries (keeps pairing data)
  ./install.sh -h | --help         Show this help message

Notes:
  • When run as a regular user, binaries are installed to ~/.local/bin with a user service.
  • When run as root / sudo, binaries are installed to /usr/local/bin with a system service
    (defaults to SUDO_USER when invoked via sudo, or override with --user USER).
EOF
    fi
}

HERE=$(cd "$(dirname "$0")" && pwd)
ACTION="install"
TARGET_USER=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        -h|--help)
            usage
            exit 0
            ;;
        uninstall|remove|--uninstall)
            ACTION="uninstall"
            shift
            ;;
        --user|-user)
            [[ $# -ge 2 ]] || { say "错误：--user 需要指定用户名" "Error: --user requires a username" >&2; exit 2; }
            TARGET_USER="$2"
            shift 2
            ;;
        *)
            say "未知参数：$1（运行 $0 --help 查看用法）" "Unknown argument: $1 (run $0 --help for usage)" >&2
            exit 2
            ;;
    esac
done

if [[ $EUID -eq 0 ]]; then
    BIN_DIR="/usr/local/bin"
    if [[ -z $TARGET_USER && -n ${SUDO_USER:-} && ${SUDO_USER} != "root" ]]; then
        TARGET_USER="$SUDO_USER"
    fi
else
    if [[ -n $TARGET_USER ]]; then
        say "错误：--user 仅在使用 root / sudo 安装系统级服务时可用" \
            "Error: --user is only supported when installing as root / sudo" >&2
        exit 2
    fi
    BIN_DIR="${XDG_BIN_HOME:-$HOME/.local/bin}"
fi

if [[ $ACTION == "uninstall" ]]; then
    if [[ $EUID -ne 0 && -f /etc/systemd/system/pasteferryd.service ]]; then
        say "错误：检测到系统级安装（/etc/systemd/system/pasteferryd.service），请使用 sudo $0 uninstall" \
            "Error: system-wide service detected (/etc/systemd/system/pasteferryd.service), run: sudo $0 uninstall" >&2
        exit 1
    fi
    CLI_BIN="$BIN_DIR/pasteferry-cli"
    if [[ -x $CLI_BIN ]]; then
        "$CLI_BIN" service uninstall || true
    elif command -v pasteferry-cli >/dev/null 2>&1; then
        pasteferry-cli service uninstall || true
    else
        pkill -u "$(id -u)" -x pasteferryd 2>/dev/null || true
    fi
    rm -f "$BIN_DIR/pasteferry-cli" "$BIN_DIR/pasteferryd"
    say "✓ 已卸载 PasteFerry 命令行客户端（配对与数据保留在 ~/.local/share/pasteferry）" \
        "✓ Uninstalled PasteFerry CLI client (pairing and data kept in ~/.local/share/pasteferry)"
    exit 0
fi

for bin in pasteferryd pasteferry-cli; do
    if [[ ! -f "$HERE/$bin" ]]; then
        say "错误：在 $HERE 中找不到 $bin" "Error: $bin not found in $HERE" >&2
        exit 1
    fi
done

mkdir -p "$BIN_DIR"
say "▶ 安装 pasteferryd 与 pasteferry-cli 到 $BIN_DIR" "▶ Installing pasteferryd and pasteferry-cli to $BIN_DIR"
# 先拷到同目录临时文件再原子改名，避免覆盖正在运行的 pasteferryd 时触发 Text file busy
for bin in pasteferryd pasteferry-cli; do
    tmp="$BIN_DIR/.${bin}.new.$$"
    install -m 755 "$HERE/$bin" "$tmp"
    mv -f "$tmp" "$BIN_DIR/$bin"
done

SERVICE_ARGS=(service install)
if [[ -n $TARGET_USER ]]; then
    SERVICE_ARGS+=(--user "$TARGET_USER")
fi
"$BIN_DIR/pasteferry-cli" "${SERVICE_ARGS[@]}"

VERSION=$("$BIN_DIR/pasteferry-cli" version 2>/dev/null || echo "")
if [[ $ZH ]]; then
    cat <<EOF

安装完成${VERSION:+：$VERSION}
常用命令：
  查看状态      pasteferry-cli status
  启用跨网服务  pasteferry-cli config set service official
  自建服务器    pasteferry-cli config set service ws://<IP>:8787/signal
  改收件目录    pasteferry-cli config set receive-dir /path/to/inbox
  配对设备      pasteferry-cli pair        （或 pasteferry-cli join <配对码>）
  发送文件      pasteferry-cli send <设备名> <文件或文件夹...>
  收发记录      pasteferry-cli transfers
  在线升级      pasteferry-cli update
  全部帮助      pasteferry-cli --help
EOF
else
    cat <<EOF

Installed${VERSION:+: $VERSION}
Quick start:
  Check status    pasteferry-cli status
  Cross-network   pasteferry-cli config set service official
  Custom server   pasteferry-cli config set service ws://<IP>:8787/signal
  Receive folder  pasteferry-cli config set receive-dir /path/to/inbox
  Pair device     pasteferry-cli pair        (or pasteferry-cli join <CODE>)
  Send files      pasteferry-cli send <DEVICE> <PATH...>
  Transfers       pasteferry-cli transfers
  Upgrade CLI     pasteferry-cli update
  Full help       pasteferry-cli --help
EOF
fi

case ":$PATH:" in
    *":$BIN_DIR:"*) ;;
    *)
        echo
        say "提示：$BIN_DIR 当前不在 PATH 中，请将下面一行加入 ~/.bashrc 或 ~/.profile：" \
            "Note: $BIN_DIR is not in your PATH. Add this line to ~/.bashrc or ~/.profile:"
        echo "  export PATH=\"$BIN_DIR:\$PATH\""
        ;;
esac
