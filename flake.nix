{
  description = "NixOS";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    # Last nixpkgs revision with tmux 3.7c; tmux 3.8 segfaults in choose-tree.
    nixpkgs-tmux.url = "github:nixos/nixpkgs/3d5072d4576db81df6e1c7fc23eadec306677491";
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hp-tracerled = {
      url = "github:rhermens/hp-tracerled-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    wt = {
      url = "github:rhermens/wt";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    tmuxl = {
      url = "github:rhermens/tmuxl";
      # tmuxl wraps tmux on its runtime PATH, so use the same pin as the hosts.
      inputs.nixpkgs.follows = "nixpkgs-tmux";
    };
    github-stream = {
      url = "github:rhermens/github-stream";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agents = {
      url = "github:rhermens/.agents";
    };
    qmd = {
      url = "git+https://github.com/tobi/qmd?ref=refs/tags/v2.8.3";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-watch = {
      url = "github:rhermens/git-watch";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    man-mcp = {
      url = "github:rhermens/man-mcp";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    jira-stream = {
      url = "github:rhermens/jira-stream";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    exiled-exchange-2 = {
      url = "github:rhermens/exiled-exchange-2-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, disko, sops-nix, nixpkgs-tmux, determinate, nix-darwin, home-manager, lanzaboote, hp-tracerled, git-watch, exiled-exchange-2, ... }@inputs:
    let
      tmuxPin = {
        nixpkgs.overlays = [
          (final: prev: {
            tmux = (import nixpkgs-tmux {
              system = prev.stdenv.hostPlatform.system;
              config = prev.config;
            }).tmux;
          })
        ];
      };
    in
    {
      nixosConfigurations = {
        omen = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            tmuxPin
            ./nix/configuration-omen.nix
          ];
        };
        msi = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            tmuxPin
            ./nix/configuration-msi.nix
          ];
        };
        server = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = [
            tmuxPin
            ./nix/configuration-server.nix
          ];
        };
      };
      darwinConfigurations = {
        MBP-Roy = nix-darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          specialArgs = { inherit inputs self; };

          modules = [
            tmuxPin
            ./nix/configuration-darwin.nix
          ];
        };
      };
    };
}
