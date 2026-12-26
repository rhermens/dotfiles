{
  description = "NixOS";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    # The current Sentry CLI build fails its source-map integration tests.
    nixpkgs-sentry-cli.url = "github:nixos/nixpkgs/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6";
    # Keep tmuxl's build toolchain pinned; Home Manager supplies its runtime tmux.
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
      inputs.nixpkgs.follows = "nixpkgs-tmux";
    };
    tmux-agent-state = {
      url = "github:rhermens/tmux-agent-state";
      inputs.nixpkgs.follows = "nixpkgs";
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

  outputs = { self, nixpkgs, disko, sops-nix, determinate, nix-darwin, home-manager, lanzaboote, hp-tracerled, git-watch, exiled-exchange-2, ... }@inputs:
    let
      tmuxPin = {
        nixpkgs.overlays = [
          (final: prev: {
            # Drop this override once nixos-unstable includes the choose-tree fix in 3.8a.
            tmux = prev.tmux.overrideAttrs (let
              version = "3.8a";
            in {
              inherit version;
              src = prev.fetchFromGitHub {
                owner = "tmux";
                repo = "tmux";
                tag = version;
                hash = "sha256-mRgO/v2xjkkzmH5PjkQXJ3yjW4JzDM7ocHID/O/1cM8=";
              };
            });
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
