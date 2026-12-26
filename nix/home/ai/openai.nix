{ agentSkillsDir, config, lib, pkgs, ... }:
let
  codexDir =
    if config.home.preferXdgDirectories then "${config.xdg.configHome}/codex"
    else "${config.home.homeDirectory}/.codex";
in
{
  home.packages = [ pkgs.chatgpt ];

  # Home Manager merges mutable settings, so dropping the declaration leaves old hooks behind.
  home.activation.removeLegacyCodexTmuxHooks = lib.hm.dag.entryAfter [ "codexMutableSettings" ] (
    lib.hm.generators.mkImpureConfigMerger {
      inherit pkgs;
      format = "toml";
      empty = "{}";
      path = "${codexDir}/config.toml";
      staticSettings = pkgs.writeText "codex-tmux-hook-migration.toml" "";
      jqOperation = ''
        $dynamic
        | if (.hooks.Stop | type) == "array" then
            .hooks.Stop |= map(
              if (.hooks | type) == "array" then
                .hooks |= map(select(
                  .type != "command" or (
                    .command != "\"$HOME/.config/tmux/session-option-notify.sh\"" and
                    .command != "\"$HOME/.config/tmux/window-notify.sh\""
                  )
                ))
                | select(.hooks | length > 0)
              else . end
            )
            | if .hooks.Stop == [] then del(.hooks.Stop) else . end
          else . end
      '';
    }
  );

  programs.codex = {
    enable = true;
    enableMcpIntegration = true;
    mutableSettings = true;
    skills = agentSkillsDir;
    settings = {
      approval_policy = "on-request";
      approvals_reviewer = "auto_review";
      tui = {
        vim_mode_default = true;
      };
    };
  };
}
