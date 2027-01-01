---
type: Concept
title: KDE desktop
description: "Using KDE desktop on NixOS"
status: stable
tags: []
generated: { by: human:mwoodpatrick, at: 2027-01-01T16:22:17Z }
---

To nest **KWin** (`kwin_wayland`) inside **WSLg** on NixOS, launch `kwin_wayland` as a nested Wayland client connected to WSLg's host Wayland socket (`wayland-0`), while exposing a new socket (`wayland-1`) for Plasma or child applications.

______________________________________________________________________

### 1. Ensure Required Packages Are Installed in NixOS

If you do not already have KDE Plasma 6 enabled in `/etc/nixos/configuration.nix` (or want standalone KWin without enabling a display manager), add `kdePackages.kwin` (plus `kdePackages.plasma-workspace` and `konsole` if you want a full desktop shell or terminal inside it):

```nix
{ pkgs, ... }:

{
  # Keep bare-metal display managers disabled on WSL2
  services.displayManager.sddm.enable = false;

  # Enable OpenGL/Mesa for WSLg Direct3D12 acceleration
  hardware.graphics.enable = true;

  environment.systemPackages = with pkgs; [
    kdePackages.kwin
    kdePackages.plasma-workspace
    kdePackages.konsole
    wayland-utils
  ];
}

```

Apply the configuration if you modified `configuration.nix`:

```bash
sudo nixos-rebuild switch

```

*Verification:* Run `which kwin_wayland`. It should return `/run/current-system/sw/bin/kwin_wayland`.

______________________________________________________________________

### 2. Launch Nested KWin Inside WSLg

Because WSLg provides `WAYLAND_DISPLAY=wayland-0` inside `/mnt/wslg/runtime-dir` (or `$XDG_RUNTIME_DIR`), `kwin_wayland` automatically detects the parent Wayland display and opens as a floating window on Windows 11.

#### Option A: Launch Standalone Nested KWin with a Terminal (`konsole`)

Pass a startup command as the positional argument (or via `--exit-with-session`) so you have a shell inside the nested compositor:

```bash
dbus-run-session kwin_wayland --xwayland --width 1600 --height 900 --exit-with-session konsole

```

- **`--xwayland`**: Starts a nested XWayland server so legacy X11 apps also stay inside the KWin window rather than leaking to WSLg's X11 server.
- \*\*`--width` / `--height**`: Sets the initial nested window resolution in pixels.
- **`dbus-run-session`**: Isolates KWin's D-Bus session from any outer desktop or WSLg services.

*Verification:* A KWin window opens on your Windows 11 desktop containing Konsole. Inside that Konsole window, run `echo $WAYLAND_DISPLAY`—it should output `wayland-1` (confirming apps inside it attach to KWin rather than WSLg's `wayland-0`).

#### Option B: Launch a Full Nested KDE Plasma Desktop Session

To run the full Plasma taskbar, panels, and Kicker menu inside the nested WSLg window without XRDP:

```bash
dbus-run-session kwin_wayland --xwayland --width 1600 --height 900 --exit-with-session plasmashell

```

*Verification:* The full KDE Plasma desktop shell and panel render inside the floating WSLg window, and launching applications from the KDE menu opens them inside that nested KWin window.

______________________________________________________________________

### 3. Troubleshooting WSLg Graphics & Input Quirks

If the nested KWin window opens black, flickers, or logs EGL/D3D12 errors on WSL2:

1. **Force WSLg's D3D12 Gallium driver or software rendering:**

```bash
GALLIUM_DRIVER=d3d12 KWIN_COMPOSE=O2ES dbus-run-session kwin_wayland --xwayland --exit-with-session konsole

```

*(If D3D12 acceleration fails, replace `GALLIUM_DRIVER=d3d12` with `LIBGL_ALWAYS_SOFTWARE=1` to use Mesa's llvmpipe software renderer).*
2\. **Fix missing or invisible mouse cursor inside nested KWin:**
WSLg's Weston compositor sometimes clips hardware cursor planes for nested compositors. Force software cursor rendering in KWin:

```bash
KWIN_FORCE_SW_CURSOR=1 dbus-run-session kwin_wayland --xwayland --exit-with-session konsole

```

3. **Prevent outer `QT_QPA_PLATFORM=xcb` overrides:**
   If you previously forced `QT_QPA_PLATFORM=xcb` in your shell profile for an XRDP X11 setup, unset it before launching `kwin_wayland` so KWin connects to WSLg's Wayland socket (`WAYLAND_DISPLAY=wayland-0`) rather than failing or nesting inside XWayland:

```bash
QT_QPA_PLATFORM=wayland WAYLAND_DISPLAY=wayland-0 dbus-run-session kwin_wayland --xwayland --exit-with-session konsole

```

*Verification:* Move the mouse cursor across the nested KWin window and run `wayland-info | grep compositor` inside the nested terminal to confirm the active compositor is `kwin_wayland` rather than `weston`.
