{ agentSkillsDir, pkgs, ... }:
{
  home.packages = [
    pkgs.antigravity-hub
  ];

  programs.antigravity-cli = {
    enable = true;
    enableMcpIntegration = true;
    context = {
      AGENTS = ../../../ai/AGENTS.md;
    };
    skills = agentSkillsDir;
    mutableSettings = true;
    permissions = {
      allow = [ "mcp(*)" ];
      deny = [ "command(sudo)" ];
    };
    settings = {
      editorMode = "vim";
      vimInsertFirst = true;
      agentMode = "auto";
      enableTerminalSandbox = true;
      toolPermission = "always-proceed";
    };
  };
}
