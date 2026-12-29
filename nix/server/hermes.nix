{ config, inputs, ... }:
{
  imports = [ inputs.hermes-agent.nixosModules.default ];

  sops.secrets."hermes/env".restartUnits = [ "hermes-agent.service" ];
  services.hermes-agent = {
    enable = true;
    container.enable = true;
    environmentFiles = [ config.sops.secrets."hermes/env".path ];
    addToSystemPackages = true;
    extraDependencyGroups = [ "wake-openwakeword" ];
    hermesHomeFiles."SOUL.md" = ../../ai/SOUL.md;
    settings.skills.external_dirs = [ "${inputs.agents}/skills" ];
    mcpServers.home-assistant = {
      url = "http://127.0.0.1:8123/api/mcp";
      headers.Authorization = "Bearer \${HOME_ASSISTANT_MCP_TOKEN}";
    };
    settings.model = {
      provider = "openai-codex";
      default = "gpt-6.2-sol";
    };
    settings.wake_word = {
      enabled = true;
      capture = "client";
      surface = "gui";
      # The pinned Nix wheel omits the model bundled in the source.
      openwakeword.model = toString (builtins.path {
        path = inputs.hermes-agent.outPath + "/speech/wake_word/wakewords/hey_hermes.tflite";
        name = "hey_hermes.tflite";
      });
    };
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

  systemd.services.hermes-agent = {
    unitConfig.ConditionFileNotEmpty = config.sops.secrets."hermes/env".path;
    # Hermes writes settings during activation without changing the service unit.
    restartTriggers = [ (builtins.hashString "sha256" (builtins.toJSON config.services.hermes-agent.settings)) ];
  };
}
