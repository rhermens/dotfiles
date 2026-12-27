{ ... }:
let
  contextWindow = 32768;
in
{
  services.ollama = {
    enable = true;
    environmentVariables = {
      OLLAMA_CONTEXT_LENGTH = toString contextWindow;
      OLLAMA_FLASH_ATTENTION = "1";
      OLLAMA_KV_CACHE_TYPE = "q8_0";
      OLLAMA_MAX_LOADED_MODELS = "1";
    };
  };

  programs.pi-coding-agent.models.providers.ollama = {
    api = "openai-completions";
    apiKey = "ollama";
    baseUrl = "http://127.0.0.1:11434/v1";
    models = [
      {
        id = "bonsai-2:27b";
        inherit contextWindow;
        reasoning = true;
        input = [ "text" "image" ];
      }
      {
        id = "gpt-oss:20b";
        inherit contextWindow;
        reasoning = true;
        input = [ "text" ];
      }
      {
        id = "qwen3.8:27b";
        inherit contextWindow;
        reasoning = true;
        input = [ "text" "image" ];
        samplingParams = {
          temperature = 1.0;
        };
      }
    ];
  };
}
