<p align="center">
  <img src="docs/assets/icon.png" width="112" height="112" alt="PasteFerry icon">
</p>

<h1 align="center">PasteFerry</h1>

<p align="center">
  <strong>P2P clipboard sync and file transfer.</strong><br>
  P2P direct on your LAN and across networks; nothing goes through a cloud. End-to-end encrypted,
  with an encrypted relay only if hole punching fails. Clipboard sync, searchable history and file
  transfer for Mac, Windows and Linux without a shared account. Android can also connect across
  networks. The phone web page transfers files on your local network.
</p>

<p align="center">
  <a href="https://pasteferry.cc/en/download/"><strong>Download</strong></a>
  ·
  <a href="https://pasteferry.cc/en/">Website</a>
  ·
  <a href="https://pasteferry.cc/en/features/">Features</a>
  ·
  <a href="README.zh-CN.md">简体中文</a>
  ·
  <a href="README.tr.md">Türkçe</a>
  ·
  <a href="https://gitee.com/baiyuze/pasteferry/releases">Gitee mirror</a>
</p>

<p align="center">
  <img src="https://img.shields.io/github/v/release/baiyuze/pasteferry?color=0A66D8" alt="Release">
  <img src="https://img.shields.io/badge/connection-P2P%20direct%2C%20across%20networks-0A66D8" alt="Connection: P2P direct, across networks">
  <img src="https://img.shields.io/badge/macOS-13%2B-1D1D1F" alt="macOS 13+">
  <img src="https://img.shields.io/badge/Windows-10%20%2F%2011-1D1D1F" alt="Windows 10 / 11">
  <img src="https://img.shields.io/badge/Linux-x64%20%2F%20ARM64-1D1D1F" alt="Linux x64 / ARM64">
  <img src="https://img.shields.io/badge/Android-9%2B%20arm64-1D1D1F" alt="Android 9+ arm64">
  <img src="https://img.shields.io/badge/Web-any%20browser-1D1D1F" alt="Web, any browser">
  <img src="https://img.shields.io/badge/license-AGPL--3.0-6E6E73" alt="AGPL-3.0 License">
</p>

<p align="center">
  <picture>
    <source type="image/webp" srcset="https://pasteferry.cc/assets/product-demo.webp">
    <img src="docs/assets/product-demo.gif" width="936" alt="Animated PasteFerry walkthrough: Android and desktop direct connections, pairing, clipboard sync, file transfers, contacts, Quick Paste, Favorites, phone web transfers, history retention and themes">
  </picture>
</p>

<p align="center">If PasteFerry helps you, a ⭐ star helps more people find it.</p>

## Why

Universal Clipboard needs the same Apple ID and both Macs close by. AirDrop makes you accept every time, and also only works nearby. Messaging yourself means manual downloads and your files on someone else's server. With one Mac and one Windows PC, or one computer at home and one at the office, none of the built-in options work.

With PasteFerry you pair two computers once. After that, copy on one and paste on the other. On the LAN and across networks, they connect P2P; content never goes through anyone's server. Everything you copied stays in your history: press <kbd>⌥V</kbd> (<kbd>Alt</kbd>+<kbd>V</kbd> on Windows and Linux) to find it and paste it into the app you're using.

| | PasteFerry | Universal Clipboard | AirDrop | Chat apps |
|---|:-:|:-:|:-:|:-:|
| P2P direct, on the LAN and across networks | ✓ | Nearby only | Nearby only | Via their servers |
| Different Apple IDs | ✓ | — | Needs accepting | ✓ |
| Paste right away, nothing to accept | ✓ | ✓ | — | — |
| Between Mac and Windows | ✓ | — | — | ✓ |
| Files and whole folders | ✓ | Unreliable | ✓ | Zipped |
| History of what you copied | ✓ | — | — | Scroll back |
| Only your devices can decrypt content | ✓ | ✓ | ✓ | — |

## At its core: direct connections, on the LAN and across networks

Devices connect P2P: directly on the LAN with no server, by hole punching across networks. Content goes straight from one device to the other, not through anyone's server.

```mermaid
flowchart LR
    A["Computer A<br>copy here"] -- "signaling: exchange connection info" --> S[("Official service<br>or your own server")]
    B["Computer B<br>paste here"] -- signaling --> S
    A <== "direct, NAT hole punching · DTLS end-to-end" ==> B
    A -. "only if that fails: encrypted relay" .-> S
```

- **Same network: no server, full LAN speed.** Devices find each other over mDNS and pair with a code. Send Files between computers uses an encrypted TCP fast link: a 1 GB file went from a Mac to a Linux VM at 144 MB/s. The Android app and the phone web page also transfer directly on the LAN.
- **Hole punching across networks.** The official service or your own server handles signaling only (WebRTC, built on [pion](https://github.com/pion/webrtc)).
- **Networks with several uplinks.** Networks with two ISPs pick an uplink per destination. PasteFerry asks several STUN servers from one shared UDP port, learns its address on every uplink and sends them all to the peer, and decides which side sends first to get past routers that lock a port. A Mac on a network with four uplinks connects directly to one on a home connection.
- **Mobile data and portable Wi‑Fi (2.13).** Many carrier NATs give every destination a new port, but hand the ports out in sequence. PasteFerry spots the pattern and predicts the next ports, so a laptop on a phone hotspot or a portable Wi‑Fi router connects directly. Only NATs that pick ports at random still need the relay.
- **IPv6 (2.13).** When both computers have public IPv6 addresses, they connect directly over IPv6, with no NAT to cross.
- **Router port mapping (2.14).** When the router supports UPnP, NAT-PMP or PCP and has a public address, PasteFerry opens a port on it, so the other device reaches it directly.
- **Fast across distances (2.12).** When a direct transfer between networks stays slow, PasteFerry opens parallel connections and keeps them only if they help.
- **Relay only as a fallback.** The relay forwards end-to-end encrypted packets it can't read and rides out network stalls of up to 35 seconds; the connection switches back to direct once punching succeeds while idle. **Devices** shows whether each computer is Direct or Relay.
- **Fingerprints checked at pairing.** Both screens show the same two lines, and every later message is signed, so the server can't impersonate your device.
- **Tested in a lab on every commit.** The [NAT traversal lab](tools/natlab) uses Linux network namespaces and iptables to model home routers, multi-uplink networks, port-randomizing NATs and more — 21 scenarios run against PasteFerry's real connection code. Port prediction is tested on pion's virtual network: a sequential symmetric NAT connects directly with it and fails without it.

Cross-network direct connections work between the Mac, Windows, Linux and Android apps. On Android, turn on **Use Service** in the **Service** tab and turn on **Service** on the other device. The phone web page runs on the local network.

Details: [how it works](https://pasteferry.cc/en/how/), and the design notes (Chinese) on [NAT traversal](design/nat-traversal.md) (multi-uplink networks, port prediction, IPv6) and [local network mode](design/lan-mode.md).

## Features

### Copy here, paste there

- **Text, rich text, images, files and whole folders.** What you copy is what comes out on the other side.
- **Size-aware transfer.** Anything under 50 MB (adjustable) is sent as you copy; larger files sync as a record you fetch when you need them.
- **Nothing lost while offline.** What you copy meanwhile lands in the other computer's history once it's back.

### Send Files (Android support in 2.8)

- Open **Send Files** and your paired computers appear on a radar. Drop files or whole folders onto one and they go straight to it.
- **Any size.** Progress, speed and time left are shown; if the connection drops, the transfer resumes where it stopped, and every file is checked with SHA-256.
- Received files go to Downloads (changeable) and stay out of your clipboard history. Desktop apps need 2.5 or later; Android needs 2.8 or later. For cross-network transfers, Android needs 2.15.0 or later with Service enabled on both devices.

### Send to contacts (new in 2.6)

- Someone else's computer doesn't need pairing: add them as a **contact** with a one-time contact code, then drop files on their avatar, with a short note if you like.
- **They decide.** Every batch shows a request (who, which files, your note) and arrives only once accepted; trusted contacts can be set to accept automatically.
- **You decide who can send**: no one, contacts only (default), or everyone on the local network for 10 minutes.
- Contacts only exchange files and images. They never see your clipboard, history or other devices. On different networks, both sides turn on the service. Both computers need 2.6 or later.

### Share files from other apps (new in 2.12.2)

System menus use the system language; confirmation screens use the app language. All 18 interface languages are covered.

Select files, choose **PasteFerry**, review the batch and pick one paired receiving device. Sharing uses Send Files and does not add the files to clipboard sync.

- **Android 9+**: choose PasteFerry in the system share sheet. Files, photos and videos are supported; text and links are not included yet.
- **Mac**: in Finder, right-click the files and choose **Services → Send with PasteFerry**. Enable the service in the system’s Services settings if hidden.
- **Windows**: use **Send with PasteFerry** in the classic right-click menu. On Windows 11, open **Show more options** first. The installer has an optional menu task; portable builds do not register it automatically.
- **Linux**: open **Settings → Send Files → Install menus** for Nautilus Scripts and Dolphin. The tarball’s `install.sh` also installs these entries; use **Remove menus** before uninstalling a manually installed entry.

### Quick paste

- Press <kbd>⌥V</kbd> (<kbd>Alt</kbd>+<kbd>V</kbd> on Windows and Linux) in any app and your history appears in the middle of the screen.
- Type to search — Chinese text matches by pinyin, too.
- Press <kbd>1</kbd>–<kbd>9</kbd> or Return and the item is pasted where your cursor was; <kbd>⇧</kbd><kbd>↩</kbd> pastes plain text, <kbd>⌘</kbd><kbd>↩</kbd> only copies. Change or turn off the shortcut in Settings.

### History and favorites

- **History** keeps copied items for 3 days by default. Filter by text, links, images or files. Rest the pointer on an item to see the full text, a larger image or every file name.
- **Never clean up history** keeps copy history and its downloaded content on the device where you enable it. On Android 2.15.0, open **Settings → History**. On Mac, Windows and Linux 2.15.1 or later, open **Settings → Storage**. Each device has its own setting.
- **Favorites**: star what you reuse to keep a copy. Favorites never expire and survive clearing your history.

<table>
  <tr>
    <td><img src="docs/assets/screenshots/en/hover-dark.png" alt="History: resting the pointer on meeting notes shows their full text"></td>
    <td><img src="docs/assets/screenshots/en/favorites-dark.png" alt="Favorites: a report template, a stock reply, a download link and more"></td>
  </tr>
</table>

### Themes (new in 2.10)

- **Settings → Appearance** lists the built-in themes (Default and Pixel) and your custom ones, with light, dark or match-the-system.
- **Pixel** uses a bitmap font, notched blocks and bevelled buttons on a neutral graphite or paper palette with a pixel-green accent. A night or daytime scene sits in the header, a campfire or small house at the bottom of the sidebar, empty pages get pixel illustrations, and Send Files flies a paper plane and bursts into stars when it's done. CRT scanlines are optional.
- **Custom themes**: duplicate a built-in theme, import or export `.pasteferry-theme.json` files, delete the ones you don't need. Saving checks text contrast and warns when something would be hard to read.
- **Ask an AI to make one**: `pasteferry-cli mcp` lets Claude, Cursor and other MCP apps design, check and apply a theme (see [below](#make-a-theme-with-ai-mcp)).
- A theme applies only to the device you set it on (on a computer, the main window and quick paste) and isn't synced. The Android app picks its own theme in its Settings → Appearance.

<table>
  <tr>
    <td><img src="docs/assets/screenshots/en/pixel-history-dark.png" alt="History in the Pixel theme: night mountains and a moon in the header, a tent and campfire in the sidebar"></td>
    <td><img src="docs/assets/screenshots/en/pixel-appearance-dark.png" alt="Settings → Appearance: built-in and custom themes, Import theme and Ask AI to make a theme"></td>
  </tr>
</table>

### And

- Runs in the background, starts at login, recovers from crashes; checks for updates and installs them after you confirm.
- 18 interface languages: English, Simplified Chinese, Traditional Chinese (Taiwan and Hong Kong), Japanese, Korean, Arabic (right to left), German, French, Spanish, Portuguese (Brazil), Italian, Russian, Ukrainian, Polish, Turkish, Vietnamese and Indonesian.

## Get started

New here? The **[quick start](https://pasteferry.cc/en/start/)** walks through it with screenshots.

**1. Install the app** on each computer from the **[download page](https://pasteferry.cc/en/download/)**:

- **Mac** (macOS 13+): [Apple silicon](https://github.com/baiyuze/pasteferry/releases/latest/download/PasteFerry-mac-apple-silicon.dmg) or [Intel](https://github.com/baiyuze/pasteferry/releases/latest/download/PasteFerry-mac-intel.dmg); a [universal](https://github.com/baiyuze/pasteferry/releases/latest/download/PasteFerry.dmg) build runs on both.
- **Windows** 10/11: [installer](https://github.com/baiyuze/pasteferry/releases/latest/download/PasteFerry-Setup.exe) or [portable zip](https://github.com/baiyuze/pasteferry/releases/latest/download/PasteFerry-windows-x64.zip).
- **Android** 9 or later, arm64: **[APK](https://github.com/baiyuze/pasteferry/releases/latest/download/PasteFerry-android-arm64.apk)** (Android asks before installing it). Install on each Android device and pair in **Devices → Add device**. For different networks, turn on **Service** on both devices first.
- **Any phone or tablet, nothing to install**: turn on **Devices → Phone web transfer** on the computer and scan the code shown there. The page in the phone's browser lists the records from the computer, copies a text to the phone, and sends text, photos and files back. It works on the same local network and the contents are encrypted.
- **iPhone and iPad**: there is no app yet, because distributing one needs an Apple developer certificate. Use the web page above instead; it does the same things in Safari.
- **Linux** (X11, or Wayland with XWayland): `.deb` for Ubuntu and Debian ([x64](https://github.com/baiyuze/pasteferry/releases/latest/download/PasteFerry-linux-amd64.deb), [ARM64](https://github.com/baiyuze/pasteferry/releases/latest/download/PasteFerry-linux-arm64.deb)), or `tar.gz` for other distributions ([x64](https://github.com/baiyuze/pasteferry/releases/latest/download/PasteFerry-linux-amd64.tar.gz), [ARM64](https://github.com/baiyuze/pasteferry/releases/latest/download/PasteFerry-linux-arm64.tar.gz)) — extract it and run `./PasteFerry/install.sh` to add it to the app menu.
- **Linux headless (CLI client)**: for servers, NAS and SSH hosts without a GUI ([x64](https://github.com/baiyuze/pasteferry/releases/latest/download/pasteferry-cli-linux-amd64.tar.gz), [ARM64](https://github.com/baiyuze/pasteferry/releases/latest/download/pasteferry-cli-linux-arm64.tar.gz)), with no GTK or X11 dependencies — extract and run `./install.sh` to register the background service, then pair, send/receive files and update via `pasteferry-cli` (run `pasteferry-cli --help` for full usage).

The Mac app isn't notarized by Apple and the Windows app isn't code-signed yet: on Mac, allow it once under **System Settings → Privacy & Security → Open Anyway**; on Windows, click **More info → Run anyway**. Then click **Turn on background sync**, and allow PasteFerry when Windows Firewall asks, or when macOS asks to find devices on your local network. To let quick paste paste for you on a Mac, press <kbd>⌥V</kbd>, click **Allow…** and turn PasteFerry on under Accessibility.

**2. Pair.** On one computer, **Devices → Add device → Show a code**; on the other, **Enter a code**. Confirm only if both screens show the same two fingerprint lines. From then on, copy on either one and paste on the other.

**3. Connect across networks.** Pick how the computers find each other; on a single network you can skip this. Content then goes directly between them whenever a direct path exists:

| Way | Best for | You need |
|---|---|---|
| **[Official service](https://pasteferry.cc/en/official/)** | Different networks, no server of your own | Turn on **Use the service** in Settings → Connection on each computer (off by default). Relay, used only when a direct connection fails, currently allows 100 MB a day; direct traffic doesn't count |
| **[Same network](https://pasteferry.cc/en/lan/)** | Computers behind one router | Nothing |
| **[Public server](https://pasteferry.cc/en/cloud/)** | Full control | A Linux VM with a public IP; the smallest is enough |
| **[Tailscale](https://pasteferry.cc/en/tailscale/)** | Across networks without a server | [Tailscale](https://tailscale.com) on every computer; enter the other's Tailscale address when pairing |

Self-hosting takes one install command; see the [server deployment guide](server/deploy/README.md) (Linux, macOS, Windows, Docker).

| | Requirement |
|---|---|
| **Mac app** | macOS 13 Ventura or later; Apple silicon and Intel |
| **Windows app** | Windows 10 and 11, x64 |
| **Linux app** | Desktop: x64 or ARM64, X11 or Wayland with XWayland, GTK 3; Headless CLI: any Linux x64 or ARM64 (static binaries for file transfer and web transfer) |
| **Server** | Optional: Linux (x86_64, ARM64; systemd or Docker), macOS, or Windows 10/11 x64 |
| **Android app** | 9 or later, arm64; Android asks before installing it |
| **Phone web page** | Any phone or tablet on the same network; nothing to install |
| **iPhone / iPad** | No app: distributing one needs an Apple developer certificate, and iOS doesn't let apps watch the clipboard in the background. Use the web page instead |

### Install the Mac app with Homebrew

The official tap installs the desktop app and links its bundled CLI into your command path:

```sh
brew tap baiyuze/tap
brew install --cask baiyuze/tap/pasteferry
```

If PasteFerry was installed manually, quit it and move the existing `/Applications/PasteFerry.app`
out of the way first. Keep application data to preserve pairings, history and settings.
Open the installed app, enable background sync and grant the requested permissions.
To update through Homebrew, including this app's built-in updater support:

```sh
brew update
brew upgrade --cask --greedy baiyuze/tap/pasteferry
```

Uninstall with `brew uninstall --cask baiyuze/tap/pasteferry`; user data is preserved.
See the [official tap](https://github.com/baiyuze/homebrew-tap).

### Command-line queries (2.9 and later)

Desktop packages include `pasteferry-cli`. Homebrew links it into your command path.
For a manually installed Mac app, use `/Applications/PasteFerry.app/Contents/Helpers/pasteferry-cli`;
on Windows, use `pasteferry-cli.exe` from the installation folder; on Linux, use `pasteferry-cli`.

```sh
pasteferry-cli version
pasteferry-cli -json status
pasteferry-cli -json devices
pasteferry-cli -json history
pasteferry-cli -json config get
```

`version` works without the background service. Other queries read the current user's running service.
Put `-json` before the command to receive an `ok`/`data` or `ok`/`error` JSON response.
History returns the latest 20 record summaries. Without `-json`, output remains human-readable.
Use `-data-dir DIR` to select an existing running instance; the CLI does not start a service.
See the [CLI JSON reference](design/cli-json.md) for the supported read-only queries and output format.

### Make a theme with AI (MCP)

`pasteferry-cli mcp` is an MCP server (2.10 and later). Add it to an AI app, then ask for a theme — for example "make me a cyberpunk theme". The AI reads the theme format, picks colors, checks contrast, saves the theme and applies it. It can only read and write themes and background images; it never sees your history, devices or contacts. Settings → Appearance → **Ask AI to make a theme** shows the configuration with this computer's path filled in.

Claude Desktop and Cursor (`~/.cursor/mcp.json`):

```json
{
  "mcpServers": {
    "pasteferry": {
      "command": "/Applications/PasteFerry.app/Contents/Helpers/pasteferry-cli",
      "args": ["mcp"]
    }
  }
}
```

Claude Code:

```sh
claude mcp add pasteferry -- /Applications/PasteFerry.app/Contents/Helpers/pasteferry-cli mcp
```

On Windows the command is `%LOCALAPPDATA%\Programs\PasteFerry\pasteferry-cli.exe`; with the Linux `.deb` it's `/usr/bin/pasteferry-cli`. The background service must be running. See [Make a theme with AI](guide/ai-themes.md) for the tools and more examples.

## Documentation

- [How it works](guide/how-it-works.md): architecture, NAT traversal, security model, fallbacks, lessons learned
- [Troubleshooting](guide/troubleshooting.md) and known limitations
- [Make a theme with AI](guide/ai-themes.md) (MCP)
- Guides with screenshots: [quick start](https://pasteferry.cc/en/start/) · [official service](https://pasteferry.cc/en/official/) · [same network](https://pasteferry.cc/en/lan/) · [public server](https://pasteferry.cc/en/cloud/) · [Tailscale](https://pasteferry.cc/en/tailscale/)
- [Server deployment](server/deploy/README.md), [building from source](guide/building.md)
- Design notes (Chinese): [NAT traversal on multi-uplink networks](design/nat-traversal.md), [local network mode](design/lan-mode.md), [quick paste and favorites](design/quick-paste-and-favorites.md), [Send Files](design/send-files.md), [Windows client](design/windows-client.md), [themes](design/themes.md), [pixel theme](design/pixel-theme.md), [MCP](design/mcp.md)
- [Privacy](PRIVACY.md), [security](SECURITY.md), [official service protocol](design/official-gateway.md)
- [Changelog](CHANGELOG.md)

## Contributing

Please read the [contribution guidelines](CONTRIBUTING.md) before opening a pull request.
Keep each PR focused on one independent goal, including its related tests and documentation.
Discuss larger changes in an issue first and describe the checks you actually ran in the PR template.

## Support the project

PasteFerry is free and open source. If it helps you, **a ⭐ star** is the best support and helps others who need it find it. Questions and ideas are welcome as [issues](https://github.com/baiyuze/pasteferry/issues).

## License

PasteFerry is free and open source under the [GNU AGPL-3.0](LICENSE): anyone, companies included, can use and modify it, but distributing it or offering a modified version over a network means publishing your source under the same license. See [LICENSING.md](LICENSING.md) for details. Versions 1.2.0 and earlier remain under the MIT License.
