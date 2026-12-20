{ ... }:
{
  services.ollama = {
    enable = false;
    environmentVariables = {
      OLLAMA_CONTEXT_LENGTH = "32768";
    };
  };

  programs.pi-coding-agent.models.providers.ollama = {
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
}
