{ inputs, lib, pkgs, ... }:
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
}
