package main

import (
	"fmt"
	"io"
	"strings"
)

const rootHelpText = `隔空贴命令行客户端 (pasteferry-cli)

用法:
  pasteferry-cli [全局选项] <命令> [参数...]
  pasteferry-cli <命令> -h | --help
  pasteferry-cli help [命令]

全局选项:
  -h, --help          显示帮助信息（放在子命令后可查看对应子命令详情）
  -data-dir DIR       指定数据目录（Linux 默认 ~/.local/share/pasteferry）
  -json               以 JSON 格式输出只读查询（支持 version、status、devices、history、config [get]）

服务与升级（Linux 无桌面客户端）:
  service             管理后台常驻服务：install | uninstall | start | stop | restart | status | logs
  update              检查并升级命令行客户端：update [-check] [-y]
  version             打印客户端版本号

状态与配置:
  status              查看后台服务状态、连接情况与中转额度
  config              查看或修改配置：config [get] | config set <项> <值>
  nat                 查看网络出口探测、局域网发现与各设备直连/中转诊断
  watch               实时订阅状态、文件传输与好友请求事件流
  history             查看最近同步的复制记录摘要

设备与配对:
  devices             列出本机指纹与已配对设备
  pair                生成配对码并等待对端加入
  join CODE [ADDR]    输入对端配对码完成配对（跨网段可附带对端 IP/Tailscale 地址）
  nearby [NAME]       局域网搜索附近设备并发起/接受配对
  address DEV ADDR    手动指定已配对设备的局域网或 Tailscale 地址
  reconnect DEV       立即对指定设备重试直连打洞
  unpair DEV          解除与指定设备的配对

隔空传送（收发文件）:
  send [选项] DEV PATH...   发送文件或文件夹给已配对设备/好友（选项: -relay, -note TEXT）
  transfers [-v]            查看最近收到与发出的文件列表（-v 显示传输 ID）
  resume ID                 从断点继续已中断的发送任务
  cancel ID                 取消正在进行的收发任务
  accept [ID] [always]      接受好友或附近设备发来的文件（always 表示以后自动接收该好友）
  decline [ID]              拒绝发来的文件
  receive-from [范围]       查看或设置允许谁发文件：off | friends | everyone

好友管理:
  friends             查看本机名片与好友列表
  friend              管理好友：code | add CODE [ADDR] | remove NAME | auto NAME on|off
  name NAME           设置好友看到的本机显示名称
  avatar PATH|reset   设置或清除本机头像
  strangers           列出局域网内当前开启「所有人」可收文件的附近设备

其他:
  web                 局域网手机网页传输：web [on | off | invite [ADDR] | remove ID]
  mcp                 启动 MCP 服务（stdio），供 AI 读写与校验主题
`

var commandHelpText = map[string]string{
	"service": `用法:
  pasteferry-cli service <子命令> [选项]

在无桌面 Linux 上将 pasteferryd 注册为开机自启常驻服务（优先使用 systemd，无 systemd 环境自动退回后台守护进程）。

子命令:
  install [--user USER]   注册并启动后台服务（root 下默认写系统级 systemd 服务；指定 --user 可按该用户身份运行）
  uninstall               停止并移除常驻服务配置（保留配对关系与数据目录）
  start                   启动后台服务
  stop                    停止后台服务
  restart                 重启后台服务
  status                  查看服务运行状态、管理模式与数据目录
  logs [-f] [-n N]        查看服务日志（-f 持续跟随输出，-n 指定行数，默认 50）`,

	"update": `用法:
  pasteferry-cli update [-check] [-y]

从官方更新源检查最新版本（Ed25519 签名校验 + SHA-256 安装包校验），在线替换 pasteferryd 与 pasteferry-cli 并自动重启后台服务。

选项:
  -check, --check     仅检查是否有新版本与更新内容，不下载安装
  -y, -yes, --yes     跳过交互确认直接下载并升级`,

	"config": `用法:
  pasteferry-cli config [get]
  pasteferry-cli config set <配置项> <值>

查看或修改后台服务配置（修改后立即生效，无需重启服务）。

可修改的配置项:
  name <设备名>                     修改本机设备名称
  service <lan|official|ws(s)://…>  设置跨网连接方式：
                                      lan       仅局域网 / Tailscale 直连（不使用服务器）
                                      official  启用官方服务（跨网打洞 + 每日额度加密中转）
                                      ws://...  使用自建信令/中转服务器（如 ws://1.2.3.4:8787/signal）
  receive-dir <目录路径|default>    设置隔空传送接收文件的保存目录（default 恢复系统默认下载目录）
  receive <on|off>                  开启或关闭接收已配对设备发来的文件
  receive-from <off|friends|everyone> 设置允许非配对设备发文件的范围（everyone 10 分钟后自动恢复 friends）
  lan <on|off>                      开启或关闭局域网 mDNS 自动发现
  only-own-stun <on|off>            仅使用自建服务器探测网络出口（关闭公共 STUN）
  update-check <on|off>             开启或关闭后台自动检查更新

示例:
  pasteferry-cli config set name "ubuntu-nas"
  pasteferry-cli config set service official
  pasteferry-cli config set receive-dir /data/inbox`,

	"pair": `用法:
  pasteferry-cli pair

生成一个 5 分钟内有效的配对码并等待另一台设备输入。对端兑换后终端会显示两行安全指纹，核对一致后输入 y 确认配对。`,

	"join": `用法:
  pasteferry-cli join <配对码> [对方地址]

输入另一台设备生成的配对码发起配对。两台设备不在同一局域网且未开启信令服务时（例如经 Tailscale 或跨网段路由），可在第二个参数传入对方显示的 IP 地址。`,

	"nearby": `用法:
  pasteferry-cli nearby [目标设备名或ID]

在局域网内搜索同样打开了「搜索附近设备」的设备。传入目标名称时发现后自动发起配对；不传时等待对方在界面上点击本机。`,

	"devices": `用法:
  pasteferry-cli devices

列出本机设备名称、安全指纹与所有已配对设备的在线状态、连接方式（直连/中转）及收文件能力。`,

	"address": `用法:
  pasteferry-cli address <设备名或ID> <IP或主机地址>

手动告诉后台服务某台已配对设备的局域网或 Tailscale 地址（适合跨网段或 mDNS 被隔离的网络）。`,

	"reconnect": `用法:
  pasteferry-cli reconnect <设备名或ID>

立即对指定设备重新发起一次 NAT 打洞直连尝试（最多等待十余秒），并输出最新连接状态。`,

	"unpair": `用法:
  pasteferry-cli unpair <设备名或ID>

解除本机与指定设备的配对关系。`,

	"send": `用法:
  pasteferry-cli send [-relay] [-note 备注] <设备名/好友名/ID> <文件或文件夹路径...>

通过隔空传送将一个或多个文件、整个文件夹发送给已配对设备或好友，终端实时显示进度与速度。

选项:
  -relay, --relay     当无法建立 P2P 直连且使用官方服务时，允许消耗每日中转额度发送
  -note, --note TEXT  给好友或陌生设备发送文件时附带一句备注`,

	"transfers": `用法:
  pasteferry-cli transfers [-v]

列出最近 50 条发出与收到的隔空传送记录（含保存路径）。加上 -v 显示传输 ID 前缀，可用于 cancel 或 resume。`,

	"resume": `用法:
  pasteferry-cli resume <传输ID前缀>

让已中断的发送任务从断点继续传输（ID 可通过 pasteferry-cli transfers -v 查看）。`,

	"cancel": `用法:
  pasteferry-cli cancel <传输ID前缀>

取消正在进行或等待确认的收发任务（ID 可通过 pasteferry-cli transfers -v 查看）。`,

	"accept": `用法:
  pasteferry-cli accept [传输ID] [always]

接受好友或局域网陌生设备发来的文件请求。省略 ID 时自动接受最近一条等待确认的请求；加上 always 会将该好友设为以后自动接收。`,

	"decline": `用法:
  pasteferry-cli decline [传输ID]

拒绝好友或陌生设备发来的文件请求。省略 ID 时拒绝最近一条等待确认的请求。`,

	"friends": `用法:
  pasteferry-cli friends
  pasteferry-cli friend <code | add CODE [ADDR] | remove NAME | auto NAME on|off>

查看好友列表或管理好友：好友之间只能互传文件，看不到彼此的剪贴板与复制记录。`,

	"web": `用法:
  pasteferry-cli web [on | off | invite [ADDR] | remove ID]

管理内置的局域网手机网页传输服务：
  (无参数)        查看当前开关状态、监听端口与已登记手机
  on | off        开启或关闭网页传输服务
  invite [ADDR]   生成一次性访问链接（10 分钟内有效），手机或电脑浏览器打开即可收发文件
  remove ID       移除一台已登记的浏览器会话`,

	"status": `用法:
  pasteferry-cli status

查看后台服务 PID、版本、信令服务器连接状态、局域网状态、在线设备数及官方服务每日剩余中转额度。`,

	"nat": `用法:
  pasteferry-cli nat

显示后台服务最近一轮 STUN 网络出口探测详情（单出口/多出口、端口保持情况）、局域网可达性与各设备连接路径。`,

	"watch": `用法:
  pasteferry-cli watch

持续订阅并打印后台服务的实时事件流（设备上下线、文件收发进度、好友添加请求与待接收文件提示），按 Ctrl+C 退出。`,
}

func isHelpArg(s string) bool {
	return s == "-h" || s == "--help" || s == "-help"
}

func hasHelpFlag(args []string) bool {
	for _, a := range args {
		if a == "--" {
			return false
		}
		if isHelpArg(a) {
			return true
		}
	}
	return false
}

func printHelp(w io.Writer, topic string) error {
	topic = strings.TrimSpace(strings.ToLower(topic))
	if topic == "" {
		_, err := fmt.Fprint(w, rootHelpText)
		return err
	}
	if topic == "friend" {
		topic = "friends"
	}
	if text, ok := commandHelpText[topic]; ok {
		_, err := fmt.Fprintln(w, text)
		return err
	}
	return fmt.Errorf("未知命令 %q，运行 pasteferry-cli --help 查看全部可用命令", topic)
}
