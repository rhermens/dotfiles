{ config, inputs, lib, pkgs, ... }:
let
  skillsRoot = inputs.agents + "/skills";
  flattenedAgentSkills = lib.concatMapAttrs (
    category: type:
    if type != "directory" then
      { }
    else
      let
        catDir = skillsRoot + "/${category}";
      in
      if builtins.pathExists (catDir + "/SKILL.md") then
        { ${category} = catDir; }
      else
        lib.concatMapAttrs (
          skill: skillType:
          if skillType == "directory" && builtins.pathExists (catDir + "/${skill}/SKILL.md") then
            { ${skill} = catDir + "/${skill}"; }
          else
            { }
        ) (builtins.readDir catDir)
  ) (builtins.readDir skillsRoot);
in
{
  imports = [
    inputs.agents.homeManagerModules.default
  ];

  home.packages = [
    pkgs.nodejs
    pkgs.python3
    inputs.man-mcp.packages.${pkgs.stdenv.hostPlatform.system}.default

    # zstd-sys requires system libzstd instead of the bundled copy.
    (pkgs.ccusage.overrideAttrs (old: {
      buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.zstd ];
    }))
    pkgs.llmfit
    pkgs.chatgpt
    inputs.qmd.packages.${pkgs.stdenv.hostPlatform.system}.default
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    pkgs.bubblewrap
  ];

  home.file = {
    ".claude/themes".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/ai/.claude/themes";
    ".pi/agent/settings.json".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/ai/.pi/agent/settings.json";
    ".pi/web-search.json".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/ai/.pi/web-search.json";
    ".pi/agent/extensions".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/ai/.pi/agent/extensions";
    ".pi/agent/themes".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/ai/.pi/agent/themes";
    ".pi/agent/mcp.json".source = config.lib.file.mkOutOfStoreSymlink "${config.xdg.configHome}/mcp/mcp.json";
    ".gemini/config/hooks.json".source = (pkgs.formats.json { }).generate "antigravity-hooks.json" {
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
  };

  home.sessionVariables = {
    PI_JEV_AUTO = "1";
  };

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

  programs.mcp = {
    enable = true;
    servers = {
      exa = {
        url = "https://mcp.exa.ai/mcp";
      };
      man = {
        command = "man-mcp";
        args = [ "serve" ];
      };
      chrome-devtools = {
        command = "npx";
        args = [
          "-y"
          "chrome-devtools-mcp@latest"
          "--autoConnect"
        ];
      };
      atlassian = {
        url = "https://mcp.atlassian.com/v2/mcp";
      };
      home-assistant = {
        url = "https://hm.rh-development.nl/api/mcp";
      };
    };
  };

  services.ollama = {
    enable = false;
    environmentVariables = {
      OLLAMA_CONTEXT_LENGTH = "32768";
    };
  };

  programs.pi-coding-agent = {
    enable = true;
    context = ./../../ai/AGENTS.md;
    models = {
      providers = {
        ollama = {
          api = "openai-completions";
          apiKey = "ollama";
          baseUrl = "http://127.0.0.1:11434/v1";
          models = [
            {
              id = "gemma4:e4b";
              contextWindow = 32768;
              reasoning = true;
              input = [ "text" "image" ];
              samplingParams = {
                temperature = 0.4;
              };
            }
          ];
        };
      };
    };
  };

  programs.antigravity-cli = {
    enable = true;
    enableMcpIntegration = true;
    context = {
      AGENTS = ./../../ai/AGENTS.md;
    };
    skills = flattenedAgentSkills;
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

  programs.claude-code = {
    enable = true;
    enableMcpIntegration = true;
    context = ./../../ai/AGENTS.md;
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
                command = ../../terminal/.config/tmux/session-option-notify.sh;
              }
              {
                type = "command";
                command = ../../terminal/.config/tmux/window-notify.sh;
              }
            ];
          }
        ];
      };
    };
  };
}
