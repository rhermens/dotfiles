{ inputs, pkgs, ... }:
{
  home.packages = [ pkgs.chatgpt ];

  programs.codex = {
    enable = true;
    enableMcpIntegration = true;
    mutableSettings = true;
    skills = "${inputs.agents}/skills";
    settings = {
      approval_policy = "on-request";
      approvals_reviewer = "auto_review";
      hooks.Stop = [
        {
          hooks = [
            {
              type = "command";
              command = ''"$HOME/.config/tmux/session-option-notify.sh"'';
              timeout = 5;
            }
            {
              type = "command";
              command = ''"$HOME/.config/tmux/window-notify.sh"'';
              timeout = 5;
            }
          ];
        }
      ];
      tui = {
        vim_mode_default = true;
      };
    };
  };
}
