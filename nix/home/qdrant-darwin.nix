{ config, pkgs, ... }:
let
  dataDir = "${config.xdg.dataHome}/qdrant";
  logFile = "${config.home.homeDirectory}/Library/Logs/qdrant.log";
  settings = (pkgs.formats.yaml { }).generate "qdrant.yaml" {
    storage = {
      storage_path = "${dataDir}/storage";
      snapshots_path = "${dataDir}/snapshots";
    };
    service = {
      host = "127.0.0.1";
      http_port = 6333;
      grpc_port = 6334;
      # Web UI at http://localhost:6333/dashboard
      enable_static_content = true;
      static_content_dir = "${pkgs.qdrant-web-ui}";
    };
    telemetry_disabled = true;
  };
in
{
  home.packages = [ pkgs.qdrant ];

  launchd.agents.qdrant = {
    enable = true;
    config = {
      ProgramArguments = [
        "${pkgs.qdrant}/bin/qdrant"
        "--config-path"
        "${settings}"
      ];
      # Qdrant writes init markers to its working directory.
      WorkingDirectory = dataDir;
      RunAtLoad = true;
      KeepAlive = true;
      StandardOutPath = logFile;
      StandardErrorPath = logFile;
    };
  };

  home.activation.qdrantDataDir = config.lib.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p ${dataDir}
  '';
}
