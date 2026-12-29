{ config, pkgs, lib, ... }:
{
  home.file = {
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
    mutableSettings = true;
    context = ../../../ai/AGENTS.md;
    settings = {
      theme = "system";
      defaultProvider = "openai-codex";
      defaultModel = "gpt-6.2-sol";
      defaultThinkingLevel = "medium";
      terminal = {
        showTerminalProgress = true;
      };
      packages = [
        "npm:pi-web-access"
        "npm:pi-lens"
        "npm:@narumitw/pi-usage"
        "npm:pi-context-view"
        "npm:@juicesharp/rpiv-ask-user-question"
        "npm:@juicesharp/rpiv-todo"
        "npm:pi-vim"
      ] ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
        "https://github.com/earendil-works/pi-claude-code"
      ];
    };
  };
}
