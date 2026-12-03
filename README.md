# 🍋 Yuzu (柚子)

> **Unofficial, modern rule-based proxy & tunnel client for iOS**, compatible with the **Mikan** / **Kabosu** ecosystem while respecting independent branding and trademark guidelines.

> [!NOTE]
> **Неофициальный клиент / Unofficial Client:**
> Yuzu is an **independent, unofficial community-developed client** for iOS compatible with Mikan Panel and Citrus core. This project is not officially affiliated with, endorsed by, or sponsored by `getmikan` or the authors of Mikan.

![iOS 16+](https://img.shields.io/badge/iOS-16.0%2B-yellow?style=flat-square&logo=apple)
![Swift 5.9](https://img.shields.io/badge/Swift-5.9-F05138?style=flat-square&logo=swift)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-blue?style=flat-square)
![NetworkExtension](https://img.shields.io/badge/Core-NEPacketTunnel-purple?style=flat-square)
![License](https://img.shields.io/badge/License-GPL--3.0-green?style=flat-square)

---

## 🍋 Why "Yuzu" (柚子)?

In East Asian culture, **Yuzu (柚子)** is the iconic aromatic wild citrus — tangy, sharp, and revitalizing.
* **Mikan** (蜜柑) — Android rule tunnel client;
* **Kabosu** (カボス) — Desktop proxy client;
* **Citrus** — Core routing engine;
* **Yuzu** (柚子) — Native, fluid rule-based tunnel client for **iOS**.

It delivers a clean, tactile Material 3 Expressive UI with rich telemetry, smart routing rules, and instant profile management.

---

## ✨ Features

* **Mikan-Style Dashboard:**
  * Active subscription quota card (Used / Remaining data, reset date, plan expiration).
  * Tactile connection switch card with live status, IP address, and connection timer.
  * Smart Mode Selector: **Rule** (Smart Routing), **Global** (All traffic), **Direct** (Bypass).
  * Real-time upload and download speed gauges.
  * Active node preview with instant latency badge.
* **Nodes & Proxies:**
  * Protocol support: **VLESS** (Reality, Vision), **VMess**, **Trojan**, **Shadowsocks**, **Hysteria 2**, **TUIC**.
  * Auto country flag detection (🇩🇪, 🇳🇱, 🇺🇸, 🇯🇵, 🇹🇷, 🇫🇮, etc.).
  * Parallel batch ping/latency tester (TCP handshake & HTTP 204 delay test).
  * Fast search and filter by country, tag, or server address.
* **Smart Routing Engine:**
  * Rule hub supporting `DOMAIN-KEYWORD`, `DOMAIN-SUFFIX`, `IP-CIDR`, `GEOIP`, `GEOSITE`, and `MATCH`.
  * Visual badge tagging for `Proxy`, `Direct`, and `Reject` policies.
* **Real-time Telemetry & Connections Inspector:**
  * Active TCP/UDP socket tracker with destination domain, matched rule, and outbound node.
  * One-tap "Close All Connections" emergency flush.
* **Subscription Management:**
  * One-click import via **Mikan Panel** API links, Clash YAML, Sing-box JSON, or base64 URI strings.
  * Support for `subscription-userinfo` HTTP header (traffic tracking & expiry date).
  * Multiple profiles manager with activate / delete / update actions.
* **Native iOS System Integration:**
  * `NEPacketTunnelProvider` extension running in its own sandboxed process.
  * App Groups (`group.org.yuzu.app`) shared configuration and IPC.
  * **iPhone 15 Pro / 16 Action Button Support**: dedicated `ToggleTunnelIntent` allows instant connecting/disconnecting via the physical Action Button.
  * **Dynamic Island & Live Activities**: real-time telemetry pill on the Dynamic Island with animated traffic metrics, live upload/download speed, connection duration, and instant one-tap stop button.
  * **iOS 18 Control Center Widget**: custom toggle button in the Control Center drop-down for one-click proxy activation.
  * **WidgetKit Support**: system small, medium, and lock screen circular/rectangular widgets for instant status & quota tracking.
  * Clean, battery-friendly memory management.

---

## 📐 Architecture

```
┌────────────────────────────────────────────────────────┐
│  Yuzu App (SwiftUI Target)                             │
│  - HomeView / NodesView / RulesView / ActivityView     │
│  - SubscriptionsManager & MikanPanelParser             │
│  - SpeedMonitor & LatencyTester                        │
└──────────────────────────┬─────────────────────────────┘
                           │ App Group (group.org.yuzu.app)
┌──────────────────────────▼─────────────────────────────┐
│  YuzuTunnel (NetworkExtension Target)                  │
│  - NEPacketTunnelProvider                              │
│  - CitrusCoreWrapper (Citrus / Mihomo / Sing-box core) │
│  - TUN IP Stack (198.18.0.1/16 Fake-IP & DNS Engine)   │
└────────────────────────────────────────────────────────┘
```

---

## 🚀 Building & Installing

### Method 1: Xcode (Recommended for Developers)

1. Clone this repository:
   ```bash
   git clone https://github.com/YOUR_USERNAME/Yuzu.git
   cd Yuzu
   ```
2. Open `Yuzu.xcodeproj` in Xcode 15+.
3. Select your development team under:
   * **Target: Yuzu** -> `Signing & Capabilities`
   * **Target: YuzuTunnel** -> `Signing & Capabilities`
4. Set App Group to your own bundle identifier if required (e.g. `group.yourname.yuzu`).
5. Choose your connected iPhone or iOS Simulator and press **Cmd + R** (Run).

### Method 2: Sideloading (AltStore / TrollStore / SideStore / Sideloadly)

1. Download the latest `Yuzu-unsigned.ipa` from the [GitHub Actions](#) artifacts or Releases.
2. Sign the `.ipa` using:
   * **TrollStore** (permanent, no revokes, supports all entitlements);
   * **AltStore / SideStore** (7-day free developer account);
   * **Sideloadly** (macOS / Windows).

---

## 🛠️ GitHub Actions CI/CD

This repository includes a preconfigured GitHub Actions workflow (`.github/workflows/build.yml`) that builds and packages the application automatically on every commit.

---

## 👥 Contributors

* **[timurovec-ez](https://github.com/timurovec-ez)** — Creator & Maintainer
* **Antigravity (Google DeepMind)** — AI Engineering Assistant (architecture, UI, Citrus Go bridge & CI/CD)

---

## 📜 Disclaimer & Licensing

* **Yuzu** is an independent open-source project licensed under the [GNU General Public License v3.0](LICENSE).
* This project is not officially affiliated with `getmikan` or the authors of Mikan.
* In full compliance with community guidelines, this project uses its own original naming, assets, and implementation.
