{
  description = "Multi-host NixOS WSL-2 System Configuration Flake";

  inputs = {
    # Pinned stable package stream for NixOS
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";

    # Fast-moving unstable stream utilized to selectively override target mismatched services
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    # [NixOS-WSL/](https://github.com/nix-community/NixOS-WSL)
    # Modules for running NixOS on the Windows Subsystem for Linux
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # [home-manager](https://github.com/nix-community/home-manager)
    # Declarative configuration of user specific (non-global) packages and dotfiles.
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # [opencode](https://github.com/anomalyco/opencode)
    # [opencode](https://github.com/mwoodpatrick/opencode)
    # My fork of the open source AI coding agent
    opencode = {
      url = "path:/mnt/wsl/projects/git/opencode";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # [llm-agents.nix](https://github.com/numtide/llm-agents.nix/blob/main)
    # Nix packages for AI coding agents and development tools. Automatically updated daily.
    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # [claude-code-nix](https://github.com/sadjow/claude-code-nix)
    # Nix package for [Claude Code](https://claude.ai/code) with hourly updates from Anthropic's native releases
    claude-code-nix = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # ai-factory = {
    #   url = "github:olafkfreund/AIFactory";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    # [nix-agent](https://github.com/JEFF7712/nix-agent)
    # MCP server and companion skills exposing composable NixOS and Home Manager operations
    nix-agent = {
      url = "github:JEFF7712/nix-agent";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # [hermes-agent](https://github.com/NousResearch/hermes-agent)
    # The self-improving AI agent built by [Nous Research](https://nousresearch.com/).
    # journalctl --user -n 60 --no-pager
    # reporting Dec 02 06:14:56 mlwpenvy-nixos (python)[89006]: hermes-gateway.service: Unable to locate executable '/nix/store/02mp3r940di4h4h3vlc8gk932bp83lj8-hermes-agent-env/bin/python': No such file or directory
    hermes-agent = {
      url = "github:NousResearch/hermes-agent";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # [sops-nix](https://github.com/Mic92/sops-nix)
    # Secrets management for NixOS
    # Integrates sops into nixos
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # system' has been renamed to/replaced by 'stdenv.hostPlatform.system'
  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      nixos-wsl,
      home-manager,
      hermes-agent,
      sops-nix,
      ...
    }@inputs:
    let
      username = "mwoodpatrick";

      # Per-host differences only
      hosts = {
        mlwpenvy-nixos = {
          system = "x86_64-linux";
          extraModules = [
          ];
        };

        mlwpenvy360-nixos = {
          system = "x86_64-linux";
          extraModules = [
          ];
        };
      };

      mkHost =
        hostName:
        {
          system,
          extraModules ? [ ],
        }:
        let
          # pkgs-unstable = inputs.nixpkgs-unstable.legacyPackages.${system};
          # Create an 'unstable' package set from the input
          unstable = import inputs.nixpkgs-unstable {
            inherit system;
            config.allowUnfree = true;
          };
        in
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit
              inputs
              username
              hostName
              unstable
              ;
          };

          # Shared NixOS configuration & modules
          modules = [
            # Set host platform explicitly in module config
            { nixpkgs.hostPlatform = system; }

            # Pull in the Hermes module
            hermes-agent.nixosModules.default

            # Pulls in necessary architecture optimizations for running under Windows Hyper-V
            nixos-wsl.nixosModules.default

            # Import the sops-nix system module
            sops-nix.nixosModules.sops

            # Links your core layout options file directly into the graph
            ./configuration.nix

            # Machine-specific storage block mounts mapping file
            # ./hardware-configuration.nix

            # Shared Home Manager setup (omit if using standalone runner)
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                # This makes 'inputs' available specifically to your home.nix
                extraSpecialArgs = {
                  inherit
                    inputs
                    username
                    hostName
                    unstable
                    ;
                };
                sharedModules = [
                  sops-nix.homeManagerModules.sops
                ];
                # Replace with your local system user name string
                users.${username} = import ./home.nix;
              };
            }
          ]
          ++ extraModules;
        };
    in
    {
      nixosConfigurations = nixpkgs.lib.mapAttrs mkHost hosts;
    };
}
