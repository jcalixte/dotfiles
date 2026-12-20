# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This repository contains kanata keyboard remapping configuration for macOS and Linux. A single config handles both the Apple internal keyboard and the external NuPhy Air60 V2.

kanata injects keys through the **standalone Karabiner-DriverKit-VirtualHIDDevice** driver. **Karabiner-Elements is intentionally NOT installed** — see "Driver version — do NOT upgrade" below.

## Architecture / daemons

Two launchd system daemons, both `RunAtLoad` + `KeepAlive`, running as root:

- `/Library/LaunchDaemons/com.kanata.karabiner-vhid.plist` (label `com.kanata.karabiner-vhid`) — runs `Karabiner-VirtualHIDDevice-Daemon`, the userspace daemon kanata connects to for key injection. Hand-written replacement for the registration that used to live inside Karabiner-Elements' "Privileged Daemons" bundle.
- `/Library/LaunchDaemons/com.kanata.plist` (label `com.kanata`) — waits for `Karabiner-VirtualHIDDevice-Daemon` to appear, then runs `/opt/homebrew/bin/kanata`.

The DriverKit extension `org.pqrs.Karabiner-DriverKit-VirtualHIDDevice` (package **v6.2.0**, dext version 1.8.0) is an activated system extension that loads at boot.

## Restart kanata

```sh
sudo launchctl kickstart -k system/com.kanata
```

Restart the injection daemon (rarely needed):

```sh
sudo launchctl kickstart -k system/com.kanata.karabiner-vhid
```

If you want me to run a command, I'll put it in your clipboard.

## Driver version — do NOT upgrade (this is the big one)

kanata only speaks to **Karabiner-DriverKit-VirtualHIDDevice v6.2.0**. Its bundled `karabiner-driverkit` crate is built against that release's IPC, and pqrs changes the protocol between versions. A newer driver makes kanata grab the keyboard but fail to inject → **the keyboard goes completely dead** (looks unresponsive; kanata reports `driver version matched: true` only on the right version).

This actually happened: a **Karabiner-Elements update popup** bumped the driver to v8.0.0 and broke everything. Fix was to **remove Karabiner-Elements entirely** (it auto-updates the driver) and install only the standalone driver pinned at v6.2.0 (`Karabiner-DriverKit-VirtualHIDDevice-6.2.0.pkg` from pqrs GitHub releases).

- Do NOT reinstall Karabiner-Elements.
- If the driver ever gets bumped: deactivate the extension, reinstall the v6.2.0 pkg, reboot.

## macOS permissions

kanata needs two permissions, granted to the binary in System Settings → Privacy & Security:

- **Accessibility** ("Accessibilité")
- **Input Monitoring** ("Surveillance de la saisie")

They are tied to the exact kanata binary's code signature. If the binary changes, macOS silently drops the grant and the keyboard goes dead (kanata can't grab). Grant/verify while kanata runs **via launchd**, NOT via `sudo kanata` in a terminal — from a terminal, macOS attributes the permission to the terminal app instead of kanata, so it always looks "not granted." To test safely, run kanata from a temporary self-timing launchd job so a mis-grab auto-releases.

## Do NOT `brew upgrade kanata` casually

kanata is **pinned** (`brew pin kanata`, currently 1.12.0). Upgrading replaces the binary → new code signature → Accessibility/Input Monitoring grants dropped → dead keyboard until you remove the stale permission entries and re-grant for the new binary. If you must upgrade: `brew unpin kanata && brew upgrade kanata`, then re-grant both permissions.

## Keyboard dead after reboot / not working

`com.kanata` waits for the VirtualHIDDevice daemon before starting. If unresponsive after boot, first `sudo launchctl kickstart -k system/com.kanata`. If still dead, check: (1) driver still v6.2.0 (`systemextensionsctl list`), (2) both daemons running (`pgrep -x kanata`, `pgrep -x Karabiner-VirtualHIDDevice-Daemon`), (3) kanata still has Accessibility + Input Monitoring.

## Linux

Everything from "Architecture / daemons" down to "Keyboard dead after reboot" is macOS-only. On Linux the same `kanata.kbd` runs as a systemd user service, with no root and no driver:

- `kanata/kanata.service` → `~/.config/systemd/user/kanata.service` (linked by dotbot), runs `/usr/bin/kanata` from the AUR `kanata-bin` package.
- `kanata/70-kanata-input.rules` → copied by hand to `/etc/udev/rules.d/`; tags keyboards `uaccess` so the logged-in user can read them. `/dev/uinput` is already `uaccess` through Pond's own rule.

Restart: `systemctl --user restart kanata` (alias `rk`). Logs: `journalctl --user -u kanata`.

## Key mapping architecture

`kanata.kbd` structure:

- `defcfg`: `process-unmapped-keys yes`; no device filter, except that Linux skips vicinae's virtual snippet keyboard
- `@cap` (shared): caps lock is `tap-hold-press` — esc on tap, lctl on hold
- `(platform (macos) …)` blocks: `defsrc` declares only the remapped keys; `base` layer maps the F-row to brightness/media keys, esc to grv, and fn to a `tap-hold` toggling the `fn` layer, which restores F1-F12 and turns bspc into del
- `(platform (linux) …)` blocks: only caps is remapped. The Keychron handles Fn in firmware, so a kanata fn layer could never fire there

A `platform` block wraps exactly one top-level item, hence one block per `defsrc` / `defalias` / `deflayer`. `kanata --check` only validates the blocks of the OS it runs on.

Emergency exit: press physical **lctl + spc + esc** (defsrc keys, before remapping).

## Related tooling

- **autokbisw** (`~/Library/LaunchAgents/homebrew.mxcl.autokbisw.plist`): LaunchAgent that auto-switches input source when the active keyboard changes
- **Hammerspoon** (`~/.hammerspoon/init.lua`): when a Keychron or NuPhy keyboard is attached, sets the input source to `U.S. International – PC`; otherwise `French`
