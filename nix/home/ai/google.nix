{ agentSkillsDir, pkgs, ... }:
{
  home.file.".gemini/config/hooks.json".source = (pkgs.formats.json { }).generate "antigravity-hooks.json" {
    tmux-notify = {
      Stop = [
        {
          type = "command";
          command = ''"$HOME/.config/tmux/session-option-notify.sh" && printf "{}"'';
          timeout = 5;
        }
        {
          type = "command";
          command = ''"$HOME/.config/tmux/window-notify.sh" && printf "{}"'';
          timeout = 5;
        }
      ];
    };
  };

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
