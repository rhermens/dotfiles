{ config, pkgs, ... }:
let
  settingsFile = if pkgs.stdenv.hostPlatform.isDarwin then "settings.darwin.json" else "settings.json";
in
{
  home.file = {
    ".pi/agent/settings.json".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/ai/.pi/agent/${settingsFile}";
    ".pi/web-search.json".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/ai/.pi/web-search.json";
    ".pi/agent/extensions".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/ai/.pi/agent/extensions";
    ".pi/agent/themes".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/ai/.pi/agent/themes";
    ".pi/agent/mcp.json".source = config.lib.file.mkOutOfStoreSymlink "${config.xdg.configHome}/mcp/mcp.json";
  };

  home.sessionVariables = {
    PI_JEV_AUTO = "1";
  };

  programs.pi-coding-agent = {
    enable = true;
    context = ../../../ai/AGENTS.md;
  };
}
