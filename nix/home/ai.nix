{ config, inputs, lib, pkgs, ... }:
let
  homeAssistantMcp = pkgs.writeShellScript "home-assistant-mcp" ''
    token=$(cat ${lib.escapeShellArg config.sops.secrets.home_assistant_mcp_token.path})
    exec ${lib.getExe pkgs.mcp-proxy} \
      --transport streamablehttp \
      -H Authorization "Bearer $token" \
      http://server:8123/api/mcp
  '';
in
{
  imports = [
    inputs.agents.homeManagerModules.default
    ./ai/claude.nix
    ./ai/google.nix
    ./ai/ollama.nix
    ./ai/openai.nix
    ./ai/pi.nix
  ];

  _module.args.agentSkillsDir = inputs.agents.packages.${pkgs.stdenv.hostPlatform.system}.flat-skills.outPath;

  home.packages = [
    pkgs.nodejs
    pkgs.python3
    (inputs.man-mcp.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
      # Accept both the old and new Cargo build script output directory layouts.
      postInstall = lib.replaceStrings [ "*/build/man-mcp-*/out/*.1" ] [ "*/build/man-mcp*/out/*.1" ] old.postInstall;
    }))

    # zstd-sys requires system libzstd instead of the bundled copy.
    (pkgs.ccusage.overrideAttrs (old: {
      buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.zstd ];
    }))
    pkgs.llmfit
    inputs.qmd.packages.${pkgs.stdenv.hostPlatform.system}.default
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    pkgs.bubblewrap
  ];

  sops.secrets.home_assistant_mcp_token = { };

  programs.mcp = {
    enable = true;
    servers = {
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
        command = toString homeAssistantMcp;
      };
    };
  };
}
