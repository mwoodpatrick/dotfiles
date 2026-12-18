To pin a WSL-2 GUI app (such as Firefox on NixOS) to both your Windows 11 **Start menu** and **taskbar** without a flashing console window or a second taskbar icon—create a shortcut in your personal Start menu folder using a headless launcher, then make sure WSLg can find the app's icon.
``bash`

ls "/mnt/c/Users/mlwp/AppData/Roaming/Microsoft/Windows/Start Menu/Programs/NixOS"
```

### 1. Create a Pinnable Shortcut in Your Start Menu Folder

Windows 11 hides the **Pin to taskbar** option unless a shortcut's target begins with a real Windows executable path (like `C:\Windows\System32\conhost.exe` or `C:\Windows\System32\wsl.exe`).

1. Press **Win + R**, type `shell:programs`, and press **Enter** to open your personal Start Menu Programs folder (`C:\Users\<YourUsername>\AppData\Roaming\Microsoft\Windows\Start Menu\Programs`).
2. Right-click an empty space and select **New** → **Shortcut**.
3. In the **Type the location of the item** field, enter the headless command so no extra console window pops up on the taskbar:
```text
C:\Windows\System32\conhost.exe --headless C:\Windows\System32\wsl.exe -d NixOS -- firefox
```
```
```


*(Replace `NixOS` and `firefox` with your distro name and app command.)*
4. Click **Next**, name the shortcut (for example, `Firefox (NixOS)`), and click **Finish**.
5. *Verification:* Open Windows Search and type your shortcut name—it should appear in the results and list both **Pin to Start** and **Pin to taskbar** when right-clicked.



### 2. Set the Shortcut Icon

Windows shortcuts require a `.ico` file rather than a `.png` or `.svg`.

* **If the app is also installed on Windows** (e.g., Firefox): Right-click your shortcut → **Properties** → **Shortcut** tab → **Change Icon…** → paste `C:\Program Files\Mozilla Firefox\firefox.exe` to load the embedded icon directly.
* **Otherwise, convert the Linux PNG icon to `.ico` inside WSL:**
1. Locate the PNG (on NixOS/Home Manager 
2. Convert it with ImageMagick and save it to a permanent Windows folder (such as `C:\Users\<YourUsername>\Pictures\Icons\`):
```bash
WIN_USER=$(cmd.exe /c "echo %USERNAME%" 2>/dev/null | tr -d '\r')
mkdir -p "/mnt/c/Users/$WIN_USER/Pictures/Icons"

nix shell nixpkgs#imagemagick -c magick \
  /etc/profiles/per-user/$USER/share/icons/hicolor/128x128/apps/firefox.png \
  -define icon:auto-resize=256,128,64,48,32,16 \
  "/mnt/c/Users/$WIN_USER/Pictures/Icons/firefox.ico"

```


3. Right-click the shortcut → **Properties** → **Shortcut** tab → **Change Icon…** → **Browse…**, select the `.ico` file, ensure **Run** is set to **Normal window**, and click **Apply** → **OK**.


* *Verification:* The shortcut displays the app icon in `shell:programs`, Windows Search, and the Start menu.



### 3. Pin to Start Menu & Taskbar

1. Press the **Win** key and search for your shortcut name (e.g., `Firefox (NixOS)`).
2. Right-click the result and select **Pin to Start** and/or **Pin to taskbar**.

* *Verification:* The icon appears in your Start menu pinned grid and on your taskbar, and launching it opens the Linux GUI window without adding a separate console window.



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

* *Verification:* After WSL restarts and the app opens, the taskbar icon updates from the generic default icon to the app's icon. Once WSLg recognizes the `.desktop` entry, it also auto-generates a native shortcut in the Start menu under your distro's folder—pinning that auto-generated shortcut usually avoids duplicate unpinned icons when launching.

---

# Icons

On windows icons for apps such as Microsoft Edge are store in:

  "C:\Users\mlwp\AppData\Local\Microsoft\Edge\User Data\Default\Edge Profile.ico"

My NixOs icons are currently stored in:

  "C:\Users\mlwp\Pictures\Icons"

To convert an apps icon file from png into ico use
```bash
create_icon /usr/share/icons/hicolor/256x256/apps/virt-manager.png
```


