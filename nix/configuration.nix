# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

# NixOS-WSL specific options are documented on the NixOS-WSL repository:
# https://github.com/nix-community/NixOS-WSL

# access unstable packages via pkgs.pkgs-unstable
{
  config,
  lib,
  pkgs,
  inputs,
  unstable,
  username,
  hostName,
  ...
}:
{
  imports = [
    # include NixOS-WSL modules
    # ./hardware-configuration.nix
    # <nixos-wsl/modules>
  ];

  time.timeZone = "America/Los_Angeles";

  # [NixOS-WSL](https://nix-community.github.io/NixOS-WSL)
  # Core architecture switches mapping the guest VM parameters
  wsl = {
    enable = true; # Whether to enable support for running NixOS as a WSL distribution.
    defaultUser = "${username}"; # The name of the default user
    # This tells the NixOS-WSL builder to dynamically generate
    # a valid wsl.conf with interop turned off during system activation
    interop.includePath = true; # Include Windows PATH in WSL PATH
  };

  # Enable OpenGL/Mesa for WSLg Direct3D12 acceleration
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # [nix.gc](https://mynixos.com/nixpkgs/options/nix.gc)
  nix.gc = {
    automatic = true;
    dates = [ "weekly" ];
    options = "--delete-older-than 30d";
    # fred = 23; # enable for flake check
  };

  # Enable the Docker daemon service
  #  virtualisation.docker = {
  #    enable = true;
  #    # Explicitly bind the default bridge to a custom, non-overlapping subnet
  #    extraOptions = ''
  #      --bip=192.168.150.1/24
  #    '';
  #  };

  virtualisation = {
    podman = {
      enable = true;
      dockerCompat = true;
    };

    libvirtd = {
      enable = true;
    };
  };

  # [Fonts](https://nixos.wiki/wiki/Fonts)
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      liberation_ttf
      fira-code
      fira-code-symbols
      mplus-outline-fonts.githubRelease
      nerd-fonts.jetbrains-mono
      dina-font
      # proggyfonts
    ];

    fontconfig = {
      enable = true;

      defaultFonts = {
        serif = [
          "Liberation Serif"
          "Vazirmatn"
        ];
        sansSerif = [
          "Ubuntu"
          "Vazirmatn"
        ];
        monospace = [
          "Ubuntu Mono"
          "JetBrainsMono Nerd Font"
        ];
      };
    };
  };

  environment = {
    # Link application desktop entries and portal definitions
    pathsToLink = [
      "/share/applications"
      "/share/xdg-desktop-portal"
    ];

    sessionVariables = {
      # OLLAMA_API_KEY_FILE = config.sops.secrets.OLLAMA_API_KEY.path;
    };

    # Make the icon directories visible to WSLg/GTK.
    # XDG_DATA_DIRS is what Gtk looks at when it needs an icon.
    variables.XDG_DATA_DIRS = lib.mkForce "/usr/share:/run/current-system/sw/share:/etc/profiles/per-user/${username}/share";

    # Essential build tools and utilities required by modern Neovim plugins
    # (e.g., Mason compilation, Treesitter parsers, and Telescope searching)
    systemPackages = with pkgs; [
      # [adwaita](https://gnome.pages.gitlab.gnome.org/libadwaita/)
      # Building blocks for modern adaptive GNOME applications.
      adwaita-icon-theme # a modern theme used by many apps
      age # Provides age and age-keygen
      at-spi2-core
      chafa
      distrobox
      gcc
      ghostscript
      glib # C library of programming buildings blocks
      gnumake
      kmod # Provides lsmod, modprobe, rmmod, etc
      libvirt # Toolkit to interact with the virtualization capabilities of recent versions of Linux and other OSes.
      # inputs.hermes-agent.packages.${pkgs.stdenv.hostPlatform.system}.default
      mermaid-cli
      mesa-demos
      mkpasswd
      pciutils
      sops # Secrets management CLI
      ssh-to-age # Convert ssh private keys in ed25519 format to age keys
      tectonic
      timg
      virt-manager # Desktop user interface for managing virtual machines.
      wget
      xdotool # Fake keyboard/mouse input, window management, and more.if using X11 routing fallback
    ];
  };

  # Secrets Management (sops-nix)
  # [Sops-Nix encrypted secrets](https://saylesss88.github.io/installation/enc/sops-nix.html)
  # [Sops-nix options](https://dl.thalheim.io/)
  sops = {
    # Default sops file used for all secrets.
    # This will add secrets.yml to the nix store
    # should be checked into repo
    defaultSopsFile = ./secrets/secrets.yaml;
    # Default sops format used for all secrets
    defaultSopsFormat = "yaml";
    # This will automatically import SSH keys as age keys
    # age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
    # This is using an age key that is expected to already be in the filesystem
    # age.keyFile = "/var/lib/sops-nix/key.txt";
    # age.keyFile = "/home/mwoodpatrick/.config/sops/age/keys.txt";
    # Path to age key file used for sops decryptio (should not be checked into repo and be an absolute path)
    # Or if deriving from your SSH host key instead:
    # age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
    age.keyFile = "/mnt/wsl/projects/git/dotfiles/nix/wsl/sops/age/keyFile.txt";
    # This will generate a new key if the key specified above does not exist
    age.generateKey = true;

    # Declare every key from your YAML file you want extracted:
    secrets = {
      mlwp_password = {
        neededForUsers = true;
      };

      # This is the actual specification of the secrets.
      OLLAMA_API_KEY = {
        owner = "${username}";
        mode = "0400";
        format = "yaml";
      };
      hello = { };
      example_array = {
        owner = "${username}";
        mode = "0400";
        format = "yaml";
      };
      example_number = { };
      example_booleans = { };
      # Nested key (extracts 'password' from under 'database'):
      "db-password" = {
        key = "database/password";
      };

      # secrets stored in yaml file
      # "ANTHROPIC_API_KEY" = {
      # format = "yaml"# ;
      # sopsFile = ./secrets/secrets.yaml;
      # };

      # Debug me
      # "redis-token" = {
      #   format = "yaml";
      #   key = "services/redis";
      #   sopsFile = ./secrets/secrets.yaml;
      # };
    };
  };

  # Centralized tool management frameworks
  programs = {
    # Enables GSettings/dconf backend and schemas
    dconf.enable = true;

    # source .envrc files
    direnv = {
      enable = true;
      enableBashIntegration = true; # or enableZshIntegration / enableFishIntegration
      nix-direnv.enable = true;
    };

    neovim = {
      enable = true;
      defaultEditor = true; # Automatically assigns $EDITOR and $VISUAL to nvim
      viAlias = true; # Maps 'vi' command to nvim
      vimAlias = true; # Maps 'vim' command to nvim
    };

    virt-manager = {
      enable = true;
    };
  };

  # Enable NIX-LD to allow unpatched dynamic binaries (like Mason LSPs)
  # to locate their runtime interpreters automatically within the Nix store

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    wayland
    # Add other libraries if Warp throws further "not found" errors
    libxkbcommon
    # Include other GUI-related dependencies if needed
    libx11
    libxcursor
    libxrandr
    libxi
    libGL
    fontconfig
  ];

  systemd = {
    # Mask the WSL-generated mount guard unit
    units."wsl-mnt-guard.service".enable = false;

    services = {
      wsl-mnt-guard.enable = false;

      wslg-x11-writable = {
        description = "Make /tmp/.X11-unix writable while preserving WSLg X0";
        wantedBy = [ "multi-user.target" ];
        after = [ "local-fs.target" ];
        before = [ "user@.service" ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          ExecStart = pkgs.writeShellScript "fix-x11-unix" ''
            # Peel off any read-only WSLg bind mount if present
            if ${pkgs.util-linux}/bin/findmnt -no OPTIONS /tmp/.X11-unix 2>/dev/null | tail -n 1 | grep -qw ro; then
              ${pkgs.util-linux}/bin/umount -l /tmp/.X11-unix/X0 2>/dev/null || true
              ${pkgs.util-linux}/bin/umount -l /tmp/.X11-unix
            fi

            # Mount writable tmpfs if /tmp/.X11-unix is not already a writable tmpfs
            if ! ${pkgs.util-linux}/bin/findmnt -no FSTYPE,OPTIONS /tmp/.X11-unix 2>/dev/null | tail -n 1 | grep -q '^tmpfs .*rw'; then
              mkdir -p /tmp/.X11-unix
              ${pkgs.util-linux}/bin/mount -t tmpfs -o mode=1777,nosuid,nodev tmpfs /tmp/.X11-unix
            fi

            chmod 1777 /tmp/.X11-unix

            # Bind-mount WSLg's X0 socket if available and not yet mounted
            if [ -S /mnt/wslg/.X11-unix/X0 ] && ! ${pkgs.util-linux}/bin/findmnt /tmp/.X11-unix/X0 >/dev/null 2>&1; then
              touch /tmp/.X11-unix/X0
              ${pkgs.util-linux}/bin/mount --bind /mnt/wslg/.X11-unix/X0 /tmp/.X11-unix/X0
            fi
          '';
        };
      };
    };

    # By default, WSLg mounts /tmp/.X11-unix read-only (`ro`), which prevents
    # secondary X servers (such as nested Xwayland on :1) from creating new X11
    # Unix domain sockets (/tmp/.X11-unix/X1).
    #
    # Mounting a writable tmpfs on /tmp/.X11-unix BEFORE NixOS-WSL's
    # `tmp-.X11\x2dunix-X0.mount` runs allows nested Xwayland instances to bind
    # :1+ while preserving WSLg's host :0 socket bind-mount on top of it (and
    # avoids tearing down the active X0 mount unit during `nixos-rebuild switch`).
    mounts = [
      {
        what = "tmpfs";
        where = "/tmp/.X11-unix";
        type = "tmpfs";
        options = "mode=1777,nosuid,nodev";
        before = [
          "tmp-.X11\\x2dunix-X0.mount"
          "local-fs.target"
        ];
        wantedBy = [ "local-fs.target" ];
      }
    ];

    # Create a symlink /usr/share/applications -> /run/current-system/sw/share/applications
    # 'L+' creates or overrides a symbolic link:
    # L+  <target-path>  <mode>  <uid>  <gid>  <age>  <source-path>
    tmpfiles.rules = [
      "L+ /usr/share/applications - - - - /run/current-system/sw/share/applications"
      "L+ /home/${username}/.local/share/applications/ - - - - /etc/profiles/per-user/${username}/share/applications"
      "L+ /usr/share/icons - - - - /run/current-system/sw/share/icons"
      "L+ /home/${username}/.local/share/icons/ - - - - /etc/profiles/per-user/${username}/share/icons"
    ];

    # Ensure the systemd user manager is properly configured to linger
    # This allows systemd to manage user services even when you aren't logged in
    user.services.nix-daemon.wantedBy = [ "multi-user.target" ];

  };

  networking.hostName = "${hostName}";
  networking.interfaces.eth0.mtu = 1350;

  # Workaround for NixOS 26.05 activation bug under headless WSL states
  # Bypasses the broken user-space systemd reload loop during nixos-rebuild switch
  # system.activationScripts.userUnits = "";

  # Make the user-space services significantly more robust against
  # future WSL lifecycle events.
  # Ensure the systemd --user manager starts at boot and persists.
  # When you run nixos-rebuild, the system-level process finds an already-active
  # user manager to talk to.
  # to verify run "systemctl --user status"
  # loginctl show-user mwoodpatrick | grep Linger

  # Enable declarative Nix experimental features
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  users = {
    # declarative user management, contents of the user and group files
    # will simply be replaced on system activation.
    mutableUsers = false;
    users.${username} = {
      isNormalUser = true;
      description = "${username}";
      extraGroups = [
        "docker"
        "libvirtd"
        "networkmanager"
        "wheel"
      ];
      hashedPasswordFile = config.sops.secrets.mlwp_password.path;
      linger = true;
    };
  };

  #  Enable the Unfree licenses required for proprietary GPU acceleration hooks
  nixpkgs.config = {
    allowUnfree = true;

    problems.handlers = {
      # Pass an attribute set specifying how to handle broken packages
      broken = {
        action = "warn";
      };
    };

    allowUnfreePredicate =
      pkg:
      builtins.elem (lib.getName pkg) [
        "claude-code"
      ];

    permittedInsecurePackages = [
      "electron-41.10.7"
    ];
  };

  services = {
    # Core audio routing

    pipewire = {
      enable = true;
      pulse.enable = false; # Keep WSLg's PulseServer handling Windows audio output
    };

    # running a lightweight notification daemon to satisfy GLFW
    # (the windowing/input C library Kitty links against).
    dunst.enable = true;
    # services.mako.enable = true;

    # Enable the foundational D-Bus system services
    dbus.enable = true;

    # WSL-2 does not use a direct physical monitor, virtual GPU, or
    # display seat (/dev/tty0). Instead, Windows 11 handles GUI rendering
    # through WSLg, which bridges Wayland and X11 calls directly to your Windows
    # desktop as floating windows.
    # Disable desktop manager / display manager modules

    # Enable X11 and KDE Plasma 6
    #     xserver = {
    #       enable = true;
    #       xkb.layout = "us";
    #     };
    #
    #     desktopManager.plasma6.enable = true;

    greetd.enable = false;

    # Enable X11 and Plasma 6
    # instruct NixOS to pull in foundational graphical requirements:
    # Fontconfig default font directories,
    # D-Bus desktop services,
    # Polkit authentication agents,
    # OpenGL/Mesa driver hooks, and
    # XDG desktop integration rules.
    # [X Window System](https://nixos.org/manual/nixos/stable/#sec-x11)
    # Not needed for individual GUI apps (server provided by WSL-2)

    # [services.desktopManager](https://mynixos.com/nixpkgs/options/services.desktopManager)
    # services.desktopManager.plasma6.enable = true;

    # Enable the Ollama Service
    # Enable the background daemon service
    ollama = {
      enable = true;

      # use the unstable service version
      package = unstable.ollama;

      # Pre-seed and pins models to download automatically in the background
      loadModels = [
        "gemma4:12b"
        "deepseek-r1:14b"
      ];

      # Expose the API surface cleanly across internal WSL networking layers if needed
      host = "0.0.0.0";
      port = 11434;
    };

    #     hermes-agent = {
    #       enable = true;
    #
    #       # Choose your default model (e.g., routing through local Ollama or OpenRouter)
    #       settings = {
    #         model.default = "ollama/gemma4";
    #         toolsets = [ "all" ];
    #         terminal = {
    #           backend = "local";
    #           timeout = 180;
    #         };
    #         # Use the decrypted sops secret for authentication
    #         env.OLLAMA_API_KEY = "/run/secrets/OLLAMA_API_KEY";
    #       };
    #
    #       # Exposes the 'hermes' CLI tool globally in your system PATH
    #       addToSystemPackages = true;
    #
    #       # Optional: Enable container mode if the agent needs to run arbitrary package managers
    #       # container.enable = true;
    #     };
  };

  # Enable XRDP on port 3390 to avoid conflicting with Windows RDP (3389)
  # Standard XRDP (xorgxrdp) speaks only the X11 display protocol and cannot
  # host a native Wayland compositor (kwin_wayland) directly.
  # Explicitly tells GTK4 to connect to XRDP's X11 display rather than
  # looking for a Wayland socket.
  #   services.xrdp = {
  #     enable = true;
  #     port = 3390;
  #     openFirewall = true;
  #     defaultWindowManager = "${pkgs.writeShellScript "xrdp-plasma-wayland" ''
  #       exec > /tmp/xrdp-plasma.log 2>&1
  #       set -x
  #       echo "Initializing environment"
  #
  #       export XDG_RUNTIME_DIR="/run/user/$(id -u)"
  #       if [ ! -d "$XDG_RUNTIME_DIR" ]; then
  #         mkdir -p "$XDG_RUNTIME_DIR"
  #         chmod 0700 "$XDG_RUNTIME_DIR"
  #       else
  #         echo "Found XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR"
  #       fi
  #
  #       # Remove any stale lockfile from a previous crashed kwin_wayland run
  #       rm -f "$XDG_RUNTIME_DIR/wayland-1" "$XDG_RUNTIME_DIR/wayland-1.lock"
  #
  #       # Ensure startkderc disables systemdBoot in a writable config path
  #       mkdir -p "$HOME/.config"
  #       ${pkgs.kdePackages.kconfig}/bin/kwriteconfig6 --file "$HOME/.config/startkderc" --group General --key systemdBoot false
  #
  #       unset WAYLAND_DISPLAY
  #       unset DBUS_SESSION_BUS_ADDRESS
  #       unset XDG_SESSION_ID
  #       export XDG_SESSION_TYPE=wayland
  #       export XDG_CURRENT_DESKTOP=KDE
  #       export DESKTOP_SESSION=plasma
  #       export KDE_SESSION_VERSION=6
  #       export QT_QPA_PLATFORM="wayland;xcb"
  #       export GDK_BACKEND="wayland,x11"
  #       export MOZ_ENABLE_WAYLAND=1
  #       export LIBGL_ALWAYS_SOFTWARE=1
  #       export QT_QUICK_BACKEND=software
  #       export PATH="/run/current-system/sw/bin:$PATH"
  #
  #       # Save XRDP's X11 DISPLAY for vncviewer, then unset DISPLAY so kwin_wayland uses virtual backend
  #       export XRDP_X11_DISPLAY="$DISPLAY"
  #       unset DISPLAY
  #
  #       ${pkgs.dbus}/bin/dbus-run-session ${pkgs.bash}/bin/bash -c '
  #         set -x
  #         ${pkgs.kdePackages.kwin}/bin/kwin_wayland \
  #           --virtual \
  #           --socket wayland-1 \
  #           --width 1920 \
  #           --height 1080 \
  #           --xwayland \
  #           --exit-with-session \
  #           ${pkgs.kdePackages.plasma-workspace}/bin/startplasma-wayland &
  #         KWIN_PID=$!
  #
  #         # Wait up to 6s for wayland-1 socket to appear
  #         for i in $(seq 1 30); do
  #           [ -S "$XDG_RUNTIME_DIR/wayland-1" ] && break
  #           sleep 0.2
  #         done
  #
  #         WAYLAND_DISPLAY=wayland-1 ${pkgs.wayvnc}/bin/wayvnc 127.0.0.1 5900 &
  #         VNC_PID=$!
  #
  #         # Wait for wayvnc to listen on port 5900 before launching vncviewer
  #         for i in $(seq 1 20); do
  #           ${pkgs.iproute2}/bin/ss -tln | grep -q ":5900 " && break
  #           sleep 0.2
  #         done
  #
  #         DISPLAY="$XRDP_X11_DISPLAY" ${pkgs.tigervnc}/bin/vncviewer -Fullscreen -SecurityTypes None 127.0.0.1:5900
  #
  #         kill $VNC_PID $KWIN_PID 2>/dev/null || true
  #       '
  #       echo "XRDP Plasma session exited with code: $?"
  #     ''}";
  #   };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?
}
