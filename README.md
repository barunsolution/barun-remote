# BarunRemote

바른솔루션 고객용 원격지원 프로그램의 소스 코드입니다.
Source code of BarunRemote, the customer remote-support client of barun solution.

This is a **modified version** of [RustDesk](https://github.com/rustdesk/rustdesk) 1.5.3
(commit `95cca3f661f635b3cc85c04935fe8d96d8f432ef`, with `libs/hbb_common` at
`fae47e024dd83cef6aaecde0aa7d11731df11649`), licensed under AGPL-3.0 (see `LICENCE`).
It is not affiliated with or endorsed by the RustDesk project.

## Changes (November–December 2026)

- Name, icons, bundle identifier and copyright notice changed to BarunRemote
- Built-in rendezvous server and public key (`libs/hbb_common/src/config.rs`)
- Receives connections only; installation is disabled on Windows
- 6-digit IDs, numeric one-time password, server/proxy settings hidden
- macOS: wakes the display during a session, opens the matching settings pane,
  simpler Korean permission texts, minimum version 12.3, newer Flutter

## Build

- macOS: `barun/build-mac.sh`
- Windows: `barun/build-win.ps1` (Flutter 3.24.5; applies `barun/windows.patch` first)

Upstream build instructions: [docs/README-RustDesk.md](docs/README-RustDesk.md).
