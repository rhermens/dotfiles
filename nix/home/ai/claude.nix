{ config, lib, ... }:
{
  home.file.".claude/themes".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/ai/.claude/themes";

  # Claude Code discovers skills at <skills-dir>/<skill>/SKILL.md, but ~/skills
  # groups them as <category>/<skill>/SKILL.md. Flatten each leaf into
  # ~/.claude/skills so they are found.
  home.activation.flattenClaudeSkills = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    skillsSrc="${config.home.homeDirectory}/.agents/skills"
    skillsDst="${config.home.homeDirectory}/.claude/skills"

    run mkdir -p $VERBOSE_ARG "$skillsDst"

    # Drop links from a previous run. Leave home-manager's own entries alone.
    for link in "$skillsDst"/*; do
      [ -L "$link" ] || continue
      case "$(readlink "$link")" in
        "$skillsSrc"/*) run rm $VERBOSE_ARG "$link" ;;
      esac
    done

    for manifest in "$skillsSrc"/*/*/SKILL.md; do
      [ -f "$manifest" ] || continue
      dir="''${manifest%/SKILL.md}"
      run ln -sfn $VERBOSE_ARG "$dir" "$skillsDst/''${dir##*/}"
    done
  '';

  programs.claude-code = {
    enable = true;
    enableMcpIntegration = true;
    context = ../../../ai/AGENTS.md;
    marketplaces = { };
    plugins = [ ];
    lspServers = {
      vtsls = {
        command = "vtsls";
        args = [ "--stdio" ];
        extensionToLanguage = {
          ".ts" = "typescript";
          ".tsx" = "typescriptreact";
          ".js" = "javascript";
          ".jsx" = "javascriptreact";
        };
      };
      gopls = {
        command = "gopls";
        extensionToLanguage = {
          ".go" = "go";
        };
      };
      rust-analyzer = {
        command = "rust-analyzer";
        extensionToLanguage = {
          ".rs" = "rust";
        };
      };
      nixd = {
        command = "nixd";
        extensionToLanguage = {
          ".nix" = "nix";
        };
      };
    };
    settings = {
      theme = "auto";
      editorMode = "vim";
      model = "opus";
      skipAutoPermissionPrompt = true;
      permissions.defaultMode = "auto";
      disableClaudeAiConnectors = true;
      attribution = false;
      hooks = {
        Stop = [
          {
            matcher = "*";
            hooks = [
              {
                type = "command";
                command = ../../../terminal/.config/tmux/session-option-notify.sh;
              }
              {
                type = "command";
                command = ../../../terminal/.config/tmux/window-notify.sh;
              }
            ];
          }
        ];
      };
    };
  };
}
