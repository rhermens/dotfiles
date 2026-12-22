{ inputs, lib, pkgs, ... }:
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
    inputs.man-mcp.packages.${pkgs.stdenv.hostPlatform.system}.default

    # zstd-sys requires system libzstd instead of the bundled copy.
    (pkgs.ccusage.overrideAttrs (old: {
      buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.zstd ];
    }))
    pkgs.llmfit
    inputs.qmd.packages.${pkgs.stdenv.hostPlatform.system}.default
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    pkgs.bubblewrap
  ];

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
        url = "https://hm.rh-development.nl/api/mcp";
      };
    };
  };
}
