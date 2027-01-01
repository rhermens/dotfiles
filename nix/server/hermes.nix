{ config, inputs, lib, ... }:
{
  imports = [ inputs.hermes-agent.nixosModules.default ];

  sops.secrets."hermes/env" = lib.mkIf config.services.hermes-agent.enable {
    restartUnits = [ "hermes-agent.service" ];
  };
  services.hermes-agent = {
    enable = false;
    container.enable = true;
    environmentFiles = lib.optionals config.services.hermes-agent.enable [
      config.sops.secrets."hermes/env".path
    ];
    addToSystemPackages = true;
    hermesHomeFiles."SOUL.md" = ../../ai/SOUL.md;
    hermesHomeFiles."profiles/werk/SOUL.md" = ../../ai/SOUL.md;
    # The managed gateway expects these profile state directories to exist.
    hermesHomeFiles."profiles/werk/cron/.keep" = "";
    hermesHomeFiles."profiles/werk/sessions/.keep" = "";
    hermesHomeFiles."profiles/werk/logs/.keep" = "";
    hermesHomeFiles."profiles/werk/memories/.keep" = "";
    settings.skills.external_dirs = [ "${inputs.agents}/skills" ];
    mcpServers.home-assistant = {
      url = "http://127.0.0.1:8123/api/mcp";
      headers.Authorization = "Bearer \${HOME_ASSISTANT_MCP_TOKEN}";
    };
    settings.model = {
      provider = "openai-codex";
      default = "gpt-6.2-sol";
    };
    settings.wake_word.enabled = false;
    settings.webapp = {
      enabled = true;
      host = "0.0.0.0";
      port = 9120;
    };
    settings.dashboard = {
      oauth = {
        client_id = "agent:cmy7szm4a00c5mo02dqleh4yf";
      };
    };
  };

  systemd.services.hermes-agent = lib.mkIf config.services.hermes-agent.enable {
    unitConfig.ConditionFileNotEmpty = config.sops.secrets."hermes/env".path;
    # Hermes writes settings during activation without changing the service unit.
    restartTriggers = [ (builtins.hashString "sha256" (builtins.toJSON config.services.hermes-agent.settings)) ];
  };
}
