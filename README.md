# CompatPrint

**A local-first macOS utility for setting up printers and scanners without manufacturer cloud services.**

CompatPrint aims to make basic printing and scanning work through open standards and macOS-native frameworks. Core workflows should remain available on a local network without an internet connection, manufacturer account, or vendor application.

## Current status

The prototype can inspect locally configured CUPS queues and discover Bonjour-advertised IPP/IPPS printer services on the local network. Discovery identifies advertised services only; IPP capability checks, queue installation, document printing, and scanning are not yet implemented.

## Principles

- Local-first: no manufacturer cloud dependency for core workflows.
- Standards-first: prefer IPP / IPP Everywhere, Bonjour DNS-SD, and eSCL/AirScan.
- Native integration: use macOS printing infrastructure and ImageCaptureCore where appropriate.
- Honest compatibility: clearly distinguish detected, supported, and untested capabilities.
- Safe defaults: never silently change printer firmware settings or bypass hardware safety/consumable lockouts.

## Requirements

- macOS 14 or newer
- Xcode Command Line Tools / Swift 5.9+

## Build and test

```sh
swift build
swift test
swift run
```

Create a local app bundle with `./scripts/package-app.sh`. The bundle is written to `dist/CompatPrint.app`.

## Roadmap

1. [x] SwiftUI application shell and local CUPS queue inspection
2. [x] Bonjour discovery for IPP and IPPS services
3. [ ] IPP endpoint resolution and capability inspection
4. [ ] Driverless queue setup with explicit user confirmation
5. [ ] PDF/image printing and monochrome options
6. [ ] Scanner discovery using ImageCaptureCore and eSCL
7. [ ] Scan workflow and multi-page PDF export
8. [ ] Diagnostics and legacy compatibility research

## Important limitations

Not every printer exposes an open protocol. Proprietary legacy devices may need a locally installed driver. Black-only output depends on printer capabilities and firmware; software cannot guarantee bypassing a printer's hard cartridge lockout.
