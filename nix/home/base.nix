{ config, pkgs, lib, inputs, ... }:
{
  imports = [
    inputs.sops-nix.homeManagerModules.sops
    inputs.tmuxl.homeManagerModules.default
    inputs.tmux-agent-state.homeManagerModules.default
  ];

  home = {
    username = "roy";
    stateVersion = "26.05";

    packages = [
      (if pkgs.stdenv.hostPlatform.isDarwin then pkgs.glibtool else pkgs.libtool)
      pkgs.gcc
      pkgs.delta
      pkgs.hydra-check

      pkgs.tmux
      config.services.tmux-agent-state.package
      pkgs.tree
      pkgs.tree-sitter
      pkgs.neovim
      pkgs.zsh
      pkgs.antidote
      pkgs.fzf
      pkgs.ripgrep
      pkgs.fd
      pkgs.tldr
      pkgs.jq
      pkgs.fetch
      pkgs.killall
      pkgs.btop
      pkgs.socat

      pkgs.discord
      pkgs.nerd-fonts.lilex
      pkgs.nerd-fonts.symbols-only

      pkgs.google-chrome
    ];

    file = {
      ".config/git".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/core/.config/git";
      ".config/nvim".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/nvim/.config/nvim";
      ".config/tmux".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/terminal/.config/tmux";
      ".config/tmuxl".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/dev/.config/tmuxl";
      ".config/wt".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/dev/.config/wt";
    };

    sessionPath = [
      "${config.home.homeDirectory}/.local/bin"
    ];

    sessionVariables = {
      EDITOR = "nvim";
      CODING_AGENT = lib.mkDefault "agy";
      SSH_AUTH_SOCK = "${config.home.homeDirectory}/.1password/agent.sock";
      OBSIDIAN_VAULT_PATH = "${config.home.homeDirectory}/notes";
      SOPS_AGE_KEY_FILE = config.sops.age.keyFile;
    };
  };

  services.tmux-agent-state.enable = true;

  xdg.configFile."tmux-agent-state/config.toml".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/terminal/.config/tmux-agent-state/config.toml";

  sops = {
    defaultSopsFile = ../../secrets/secrets.yaml;
    defaultSopsFormat = "yaml";

    age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
  };

  programs = {
    home-manager.enable = true;
    tmuxl.enable = true;

    ssh = {
      enable = true;
      enableDefaultConfig = false;
      settings."*" = {
        IdentityAgent = "${config.home.homeDirectory}/.1password/agent.sock";
      };
    };

    zsh = {
      enable = true;
      initContent = lib.mkBefore ''# Enable Powerlevel10k instant prompt. Keep this close to the top of .zshrc.
        if [[ -r "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh" ]]; then
          source "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh"
        fi
      '';
      plugins = [
        {
          name = "p10k";
          file = "p10k.zsh";
          src = ../../terminal/.zsh/plugins;
        }
      ];
      antidote = {
        enable = true;
        plugins = [
          "romkatv/powerlevel10k"
          "zsh-users/zsh-syntax-highlighting"
          "zsh-users/zsh-autosuggestions"
          "jeffreytse/zsh-vi-mode"
        ];
      };
    };

    fzf = {
      enable = true;
      enableZshIntegration = true;
    };

    direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
    };

    man = {
      enable = true;
      package = pkgs.man;
      generateCaches = true;
    };

    eza = {
      enable = true;
      enableZshIntegration = true;
      git = true;
      icons = "auto";
    };

    bat.enable = true;
  };
}
