# CablePeek

A small Mac app that shows the USB-C link speed, or the charging power, at the screen edge next to the port when you plug something in. It stays for four seconds. Hover at that edge to see it again or eject the drive.

![Animation: a slow cable shows 480 Mb/s, a fast one 10 Gb/s, a charger 96 W, then the drive is ejected from the card](docs/cablepeek.gif)

*Illustration, not a screen recording. The texts are the ones the app shows.*

Download: https://cablepeek.pages.dev or the [latest release](../../releases/latest).

Or with Homebrew:

```sh
brew install --cask diegobruegger-prog/tap/cablepeek
```

## Good to know

- Apple Silicon, macOS 14 or later. Liquid Glass on macOS 26, frosted glass before that.
- The interface follows your preferred macOS language and supports English, German, French, Spanish, Japanese, Korean and Simplified Chinese. Corrections from native speakers are welcome.
- **Not signed and not notarized.** The build has only an ad hoc signature, so macOS warns you on first launch. You can build it yourself instead.
- Tested on a MacBook Pro with M2 Pro. Users report it working on a Mac mini with M4 Pro and a MacBook Pro with M6. Reports are welcome.
- SD card slot (since 0.5): shows the speed of the card's bus mode, for example 100 MB/s for UHS-I SDR104, with a card icon instead of the bolt. That is the limit of the slot connection, a slow card can be slower.
- Thunderbolt (since 0.5): shows the negotiated link speed, for example 40 Gb/s, when macOS reports it. Confirmed with a ThinkPad Thunderbolt 3 Dock (fix by [@odeemi](https://github.com/odeemi) in 0.8). If it only says "Thunderbolt", the value could not be read.
- Hubs and docks (since 0.8): hover the card to see every device behind it with its own speed. A device is never shown faster than the hub link in front of it.
- Charging (since 0.8): if the cable's chip allows less power than the charger offers, the card says the cable limits it, for example to 60 W.
- Cable chip (since 0.12, by [@jarnail24](https://github.com/jarnail24)): the menu also shows whether the cable is active or passive and, for passive cables, its rough length from the chip's latency value.
- Displays (since 0.12): plug in a monitor and the card shows its refresh rate, for example 60 Hz. If the display can do more at the same resolution, the card turns orange and says where to change it. Displays on HDMI are listed in the menu.
- Edge markers (since 0.6, on by default since 0.7): a small glass mark stays at the screen edge next to every port in use, so you know where to hover. Turn them off with "Show edge markers" in the menu.
- USB-A ports are not shown. On desktop Macs the card appears at the edge of the main screen.
- Link speed depends on cable, plug and device. If the cable has a readable chip, CablePeek uses it. If it cannot tell what is slow, it says so.
- Copy times are best-case estimates from the link speed, not measurements.
- It reads port information, drive names and the pointer position. It does not open your files.
- **Automatic updates are on by default.** Once a day, and shortly after launch, it asks GitHub for a newer release and installs it. Updates must carry an Ed25519 signature made with a key that is not on GitHub. Nothing about your Mac is sent, GitHub sees the request like any other. Turn it off in the menu. There is no other network use.
- It ejects only when you click the button and never forces an eject.

## Build

Needs the Xcode command line tools with a macOS 26 SDK. With the macOS 27.2 SDK from the command line tools, `@State` does not compile (the SwiftUI macro plugin ships only with full Xcode). If Xcode is installed, `build.sh` uses it automatically when the command line tools are selected.

```sh
./build.sh
open CablePeek.app
```

For bug reports, choose **Copy diagnostics** in the menu (since 0.9) and paste the text into an issue. It lists your ports, devices, Mac model and macOS version, including drive names but no serial numbers. `CablePeek.app/Contents/MacOS/CablePeek --dump` prints the same.

## How it works

Everything comes from the IORegistry: the port position (`port-location`), the USB link speed (`UsbLinkSpeed`), the cable's e-marker data, the SD card mode (`AppleSDXCSlot`) and the Thunderbolt lane speed (`IOThunderboltPort`). Ejecting uses DiskArbitration. Charging power comes from `IOPortFeaturePowerSource`, contributed by [@MohammadAG](https://github.com/MohammadAG).

## Contributing

Bug reports and pull requests are welcome, see [CONTRIBUTING.md](CONTRIBUTING.md).

For deeper cable and power diagnostics, use [WhatCable](https://github.com/darrylmorley/whatcable).

## 中文

CablePeek 是一款免费开源的 Mac 菜单栏应用（Apple Silicon，macOS 14+）。插入 USB-C 线缆、硬盘或充电器后，它会在屏幕边缘、紧挨着对应接口的位置显示实际协商的速度（例如 480 Mb/s 或 10 Gb/s）或充电功率，一眼看出哪根线只是 USB 2。下载：[Releases](https://github.com/diegobruegger-prog/cablepeek/releases/latest)，或 `brew install --cask diegobruegger-prog/tap/cablepeek`。

Built with help from Claude. MIT license. Not affiliated with Apple.

CablePeek is free. If it helps, you can [buy me a coffee](https://buymeacoffee.com/diegoespresso).
