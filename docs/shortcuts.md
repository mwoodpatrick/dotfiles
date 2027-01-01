---
type: Concept
title: Windows 11 desktop shortcuts (part 2)
description: "Managing Windows 11 desktop shortcuts for NixOS applications (part 2)"
status: stable
tags: []
generated: { by: human:mwoodpatrick, at: 2027-01-01T16:31:20Z }
---

To pin a WSL-2 GUI app (such as Firefox on NixOS) to both your Windows 11 **Start menu** and **taskbar** without a flashing console window or a second taskbar icon—create a shortcut in your personal Start menu folder using a headless launcher, then make sure WSLg can find the app's icon.
\`\`bash\`

ls "/mnt/c/Users/mlwp/AppData/Roaming/Microsoft/Windows/Start Menu/Programs/NixOS"

````

### 1. Create a Pinnable Shortcut in Your Start Menu Folder

Windows 11 hides the **Pin to taskbar** option unless a shortcut's target begins with a real Windows executable path (like `C:\Windows\System32\conhost.exe` or `C:\Windows\System32\wsl.exe`).

1. Press **Win + R**, type `shell:programs`, and press **Enter** to open your personal Start Menu Programs folder (`C:\Users\<YourUsername>\AppData\Roaming\Microsoft\Windows\Start Menu\Programs`).
2. Right-click an empty space and select **New** → **Shortcut**.
3. In the **Type the location of the item** field, enter the headless command so no extra console window pops up on the taskbar:
```text
C:\Windows\System32\conhost.exe --headless C:\Windows\System32\wsl.exe -d NixOS -- firefox
````

```
```

*(Replace `NixOS` and `firefox` with your distro name and app command.)*
4\. Click **Next**, name the shortcut (for example, `Firefox (NixOS)`), and click **Finish**.
5\. *Verification:* Open Windows Search and type your shortcut name—it should appear in the results and list both **Pin to Start** and **Pin to taskbar** when right-clicked.

### 2. Set the Shortcut Icon

Windows shortcuts require a `.ico` file rather than a `.png` or `.svg`.

- **If the app is also installed on Windows** (e.g., Firefox): Right-click your shortcut → **Properties** → **Shortcut** tab → **Change Icon…** → paste `C:\Program Files\Mozilla Firefox\firefox.exe` to load the embedded icon directly.
- **Otherwise, convert the Linux PNG icon to `.ico` inside WSL:**

1. Locate the PNG (on NixOS/Home Manager
1. Convert it with ImageMagick and save it to a permanent Windows folder (such as `C:\Users\<YourUsername>\Pictures\Icons\`):

```bash
WIN_USER=$(cmd.exe /c "echo %USERNAME%" 2>/dev/null | tr -d '\r')
mkdir -p "/mnt/c/Users/$WIN_USER/Pictures/Icons"

nix shell nixpkgs#imagemagick -c magick \
  /etc/profiles/per-user/$USER/share/icons/hicolor/128x128/apps/firefox.png \
  -define icon:auto-resize=256,128,64,48,32,16 \
  "/mnt/c/Users/$WIN_USER/Pictures/Icons/firefox.ico"

```

3. Right-click the shortcut → **Properties** → **Shortcut** tab → **Change Icon…** → **Browse…**, select the `.ico` file, ensure **Run** is set to **Normal window**, and click **Apply** → **OK**.

- *Verification:* The shortcut displays the app icon in `shell:programs`, Windows Search, and the Start menu.

### 3. Pin to Start Menu & Taskbar

1. Press the **Win** key and search for your shortcut name (e.g., `Firefox (NixOS)`).
1. Right-click the result and select **Pin to Start** and/or **Pin to taskbar**.

- *Verification:* The icon appears in your Start menu pinned grid and on your taskbar, and launching it opens the Linux GUI window without adding a separate console window.

### 4. Fix Generic Icon or Duplicate Taskbar Button (Optional)

Even when your shortcut displays the right icon, the running window on the taskbar is managed by **WSLg**, which looks for the app's `.desktop` file and `Icon=` path. If the running app shows a default generic icon:

1. Find the desktop file and icons associated with an app using find_app_assets e.g.

```bash
find_app_assets virt-manager
```

2. Copy the app's `.desktop` file into `~/.local/share/applications/` (on NixOS with Home Manager, look under `/etc/profiles/per-user/$USER/share/applications/`):

```bash
mkdir -p ~/.local/share/applications
cp -L /etc/profiles/per-user/$USER/share/applications/firefox.desktop ~/.local/share/applications/

```

3. Open the copied `.desktop` file and set `Icon=` to the full absolute path of the `.png` (replace `$USER` with your literal username, since `.desktop` files do not expand `$USER`):

```ini
Icon=/etc/profiles/per-user/<YourLinuxUser>/share/icons/hicolor/128x128/apps/firefox.png
```

4. Run `wsl --shutdown` in PowerShell or Windows Terminal, then relaunch the app from your shortcut.

- *Verification:* After WSL restarts and the app opens, the taskbar icon updates from the generic default icon to the app's icon. Once WSLg recognizes the `.desktop` entry, it also auto-generates a native shortcut in the Start menu under your distro's folder—pinning that auto-generated shortcut usually avoids duplicate unpinned icons when launching.

______________________________________________________________________

# Icons

On windows icons for apps such as Microsoft Edge are store in:

"C:\\Users\\mlwp\\AppData\\Local\\Microsoft\\Edge\\User Data\\Default\\Edge Profile.ico"

My NixOs icons are currently stored in:

"C:\\Users\\mlwp\\Pictures\\Icons"

To convert an apps icon file from png into ico use

```bash
create_icon /usr/share/icons/hicolor/256x256/apps/virt-manager.png
```

From WSL, you can create a Windows 11 shortcut (`.lnk` file) in Bash by invoking PowerShell's `WScript.Shell` COM object through `powershell.exe`. Using `C:\Windows\System32\conhost.exe --headless` as the target also ensures WSL GUI apps launch without a flashing console window and remain pinnable to the Windows 11 taskbar.

Here is a reusable Bash script that handles desktop or Start Menu placement, optional `.ico` icons, and headless WSL launching.

```bash
#!/usr/bin/env bash
set -euo pipefail

# Defaults
LOCATION="startmenu"   # "desktop" or "startmenu"
ICON_PATH=""
WORKDIR=""
DISTRO="${WSL_DISTRO_NAME:-NixOS}"

usage() {
  cat << 'EOF'
Usage: mkwinshortcut [options] <name> <target_or_linux_cmd>

Options:
  -d, --desktop         Save to Windows Desktop instead of Start Menu Programs
  -s, --startmenu       Save to personal Start Menu Programs (default, searchable & pinnable)
  -i, --icon <path>     Path to a .ico (or .exe/.dll) icon (WSL or Windows path)
  -w, --workdir <path>  Working directory (Windows path)
  -D, --distro <name>   WSL distro name for --wsl mode (default: current distro)
  --wsl                 Wrap target as a headless WSL-2 GUI command
  -h, --help            Show this help message

Examples:
  # Headless WSL-2 app in Start Menu with custom icon:
  mkwinshortcut --wsl -i "$HOME/icons/firefox.ico" "Firefox (NixOS)" "firefox"

  # Direct Windows executable on Desktop:
  mkwinshortcut -d "Notepad" 'C:\Windows\System32\notepad.exe'
EOF
  exit "${1:-0}"
}

WSL_MODE=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    -d|--desktop)   LOCATION="desktop"; shift ;;
    -s|--startmenu) LOCATION="startmenu"; shift ;;
    -i|--icon)      ICON_PATH="$2"; shift 2 ;;
    -w|--workdir)   WORKDIR="$2"; shift 2 ;;
    -D|--distro)    DISTRO="$2"; shift 2 ;;
    --wsl)          WSL_MODE=1; shift ;;
    -h|--help)      usage 0 ;;
    --)             shift; break ;;
    -*)             echo "Unknown option: $1" >&2; usage 1 ;;
    *)              break ;;
  esac
done

if [[ $# -lt 2 ]]; then
  echo "Error: <name> and <target> are required." >&2
  usage 1
fi

SHORTCUT_NAME="$1"
TARGET_INPUT="$2"

# Resolve Windows target folder
if [[ "$LOCATION" == "desktop" ]]; then
  FOLDER_PS='[Environment]::GetFolderPath("Desktop")'
else
  FOLDER_PS='[Environment]::GetFolderPath("Programs")'
fi

# Build TargetPath and Arguments
if [[ "$WSL_MODE" -eq 1 ]]; then
  TARGET_WIN='C:\Windows\System32\conhost.exe'
  ARGS_WIN="--headless C:\\Windows\\System32\\wsl.exe -d ${DISTRO} -- ${TARGET_INPUT}"
else
  # If a WSL path was passed for a Windows binary, convert it
  if [[ "$TARGET_INPUT" == /* && -e "$TARGET_INPUT" ]]; then
    TARGET_WIN="$(wslpath -w "$TARGET_INPUT")"
  else
    TARGET_WIN="$TARGET_INPUT"
  fi
  ARGS_WIN=""
fi

# Convert icon path if given as a Linux/WSL path
ICON_WIN=""
if [[ -n "$ICON_PATH" ]]; then
  if [[ "$ICON_PATH" == /* && -e "$ICON_PATH" ]]; then
    ICON_WIN="$(wslpath -w "$ICON_PATH")"
  else
    ICON_WIN="$ICON_PATH"
  fi
fi

# Escape single quotes for PowerShell single-quoted strings
ps_esc() { printf '%s' "$1" | sed "s/'/''/g"; }

NAME_PS="$(ps_esc "$SHORTCUT_NAME")"
TARGET_PS="$(ps_esc "$TARGET_WIN")"
ARGS_PS="$(ps_esc "$ARGS_WIN")"
ICON_PS="$(ps_esc "$ICON_WIN")"
WORKDIR_PS="$(ps_esc "$WORKDIR")"

powershell.exe -NoProfile -NonInteractive -Command "
  \$dir = ${FOLDER_PS};
  \$lnkPath = Join-Path \$dir '${NAME_PS}.lnk';
  \$ws = New-Object -ComObject WScript.Shell;
  \$s = \$ws.CreateShortcut(\$lnkPath);
  \$s.TargetPath = '${TARGET_PS}';
  if ('${ARGS_PS}' -ne '') { \$s.Arguments = '${ARGS_PS}' };
  if ('${ICON_PS}' -ne '') { \$s.IconLocation = '${ICON_PS}' };
  if ('${WORKDIR_PS}' -ne '') { \$s.WorkingDirectory = '${WORKDIR_PS}' };
  \$s.Save();
  Write-Host \"Created: \$lnkPath\";
"

```

### Usage Tips

- **Save & make executable:** Save it as `~/.local/bin/mkwinshortcut` and run `chmod +x ~/.local/bin/mkwinshortcut`.

- **Start Menu vs. Desktop:** The default `--startmenu` mode saves to `shell:programs` (`AppData\Roaming\Microsoft\Windows\Start Menu\Programs`), making the shortcut immediately searchable in Windows Search and eligible to pin to Start or the taskbar.

- **Converting `.png` icons to `.ico`:** Windows shortcuts require `.ico` (or `.exe`/`.dll`) files. You can convert one inside NixOS beforehand with ImageMagick:

```bash
nix shell nixpkgs#imagemagick -c magick icon.png -define icon:auto-resize=256,128,64,48,32,16 icon.ico

```

(If you hit a PNG decode delegate error with ImageMagick, use `python3Packages.pillow` or `ffmpeg` instead.)

- **Note on `--wsl` icons:** Keep your `.ico` file on the Windows filesystem (e.g., `/mnt/c/Users/<YourWindowsUser>/Pictures/Icons/`) rather than inside the WSL Linux filesystem so Windows Explorer can always load it even when WSL is stopped.
