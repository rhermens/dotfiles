{ inputs, config, lib, pkgs, ... }:
let
  # pnpm 11.27.0 is insecure. Newer pnpm requires workspace packages to stay in place during pruning.
  vueLanguageServer = (pkgs.vue-language-server.override { pnpm_11_27_0 = pkgs.pnpm_11; }).overrideAttrs (old: {
    preInstall = lib.replaceStrings [
      ''
        # the mv commands are workaround for https://github.com/pnpm/pnpm/issues/8307
        mv packages packages.dontpruneme
        CI=true pnpm prune --prod
        find packages.dontpruneme/**/node_modules -xtype l -delete
        mv packages.dontpruneme packages
      ''
    ] [ "CI=true pnpm prune --prod\n" ] old.preInstall;
  });

  wt = inputs.wt.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
    # Cargo changed the build script output directory layout. Match the man page by name.
    postInstall = lib.replaceStrings [ "-path '*/build/wt-*/out/wt.1'" ] [ "-name wt.1" ] old.postInstall;
  });
in
{
  home.packages = [
    pkgs.gcc
    pkgs.gnumake
    pkgs.cmake
    pkgs.rustup
    pkgs.go
    pkgs.python3

    pkgs.nodejs
    pkgs.bun
    pkgs.ghc
    pkgs.cmake
    pkgs.libllvm

    pkgs.typescript-language-server
    pkgs.haskell-language-server
    pkgs.lua-language-server
    pkgs.tailwindcss-language-server
    pkgs.vtsls
    vueLanguageServer
    pkgs.vscode-langservers-extracted
    pkgs.gopls
    pkgs.nixd
    pkgs.basedpyright
    pkgs.ruff
    pkgs.clang-tools

    pkgs.vscode-js-debug
    pkgs.delve

    pkgs.python314Packages.pylatexenc

    pkgs.lazygit
    pkgs.gh
    pkgs.delta
    pkgs.coreutils
    wt
    inputs.jira-stream.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.github-stream.packages.${pkgs.stdenv.hostPlatform.system}.default

    pkgs.mongodb-compass
    pkgs.mongosh
    pkgs.mongodb-tools

    inputs.nixpkgs-sentry-cli.legacyPackages.${pkgs.stdenv.hostPlatform.system}.sentry-cli
    pkgs.awscli2
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    pkgs.lldb
  ];

  home.file = {
    ".config/git".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/core/.config/git";
    ".config/nvim".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/nvim/.config/nvim";
    ".config/doom".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/emacs/.config/doom";
    ".config/tmux".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/terminal/.config/tmux";
    ".config/wt".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/dev/.config/wt";
  };

  programs.mise = {
    enable = true;
    enableZshIntegration = true;
  };

  home.sessionPath = [
    "${config.home.homeDirectory}/.cargo/bin"
  ];

  home.sessionVariables = {
    GITHUB_TOKEN = "\$(gh auth token)";
  };
}
