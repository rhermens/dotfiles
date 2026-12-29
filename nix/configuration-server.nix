{ pkgs, inputs, config, ... }:
{
  imports =
    [
      inputs.disko.nixosModules.disko
      inputs.home-manager.nixosModules.home-manager
      inputs.sops-nix.nixosModules.sops
      inputs.hermes-agent.nixosModules.default
      # Include the results of the hardware scan.
      ./hardware/hardware-configuration-server.nix
      ./disks/disks-server.nix
      ./server/home-assistant.nix
      ./x/security.nix
      ./x/sshd.nix
      ./x/tailscale.nix
      ./x/nix.nix
    ];

  nixpkgs = {
    hostPlatform = "x86_64-linux";
    config.allowUnfree = true;
  };

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    substituters = [
      "https://cache.nixos.org/"
      "https://cache.nixos-cuda.org"
      "https://cache.numtide.com"
    ];
    trusted-public-keys = [
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
    trusted-users = [ "roy" "root" ];
  };

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking = {
    hostName = "server";
    networkmanager.enable = true;
    firewall = {
      interfaces.tailscale0.allowedTCPPorts = [ 8123 ];
      extraCommands = ''
        iptables -w -A nixos-fw -p tcp -s 192.168.1.0/24 \
          --dport 8123 -j nixos-fw-accept
      '';
    };
  };

  # Set your time zone.
  time.timeZone = "Europe/Amsterdam";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "nl_NL.UTF-8";
    LC_IDENTIFICATION = "nl_NL.UTF-8";
    LC_MEASUREMENT = "nl_NL.UTF-8";
    LC_MONETARY = "nl_NL.UTF-8";
    LC_NAME = "nl_NL.UTF-8";
    LC_NUMERIC = "nl_NL.UTF-8";
    LC_PAPER = "nl_NL.UTF-8";
    LC_TELEPHONE = "nl_NL.UTF-8";
    LC_TIME = "nl_NL.UTF-8";
  };

  hardware.graphics.enable = true;

  sops.secrets."hermes/env".restartUnits = [ "hermes-agent.service" ];
  services.hermes-agent = {
    enable = true;
    container.enable = true;
    environmentFiles = [ config.sops.secrets."hermes/env".path ];
    addToSystemPackages = true;
    settings.skills.external_dirs = [ "${inputs.agents}/skills" ];
    mcpServers.home-assistant = {
      url = "http://127.0.0.1:8123/api/mcp";
      headers.Authorization = "Bearer \${HOME_ASSISTANT_MCP_TOKEN}";
    };
    settings.model = {
      provider = "openai-codex";
      default = "gpt-6.2-sol";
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

  services.printing.enable = true;
  services.samba = {
    enable = true;
    openFirewall = true;
    settings = {
      global = {
        "workgroup" = "WORKGROUP";
        "server string" = "smbnix";
        "netbios name" = "smbnix";
        "security" = "user";
        "hosts allow" = "192.168.1. 127.0.0.1 localhost";
        "hosts deny" = "0.0.0.0/0";
        "guest account" = "nobody";
        "map to guest" = "bad user";
      };
      "private" = {
        "path" = "/data/media";
        "browseable" = "yes";
        "read only" = "no";
        "guest ok" = "no";
        "create mask" = "0644";
        "directory mask" = "0755";
        "force user" = "roy";
        "force group" = "users";
      };
    };
  };

  security.sudo.wheelNeedsPassword = false;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.roy = {
    isNormalUser = true;
    description = "Roy";
    extraGroups = [ "networkmanager" "wheel" "docker" ];
    shell = pkgs.zsh;
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    users.roy = {
      imports = [ ./home-core.nix ];
    };
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    neovim
    git
    git-lfs
    unzip
    wget
    lsof
    dix
  ];

  programs.nix-ld.enable = true;
  programs.zsh.enable = true;

  virtualisation.docker.enable = true;
  virtualisation.oci-containers.backend = "docker";

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?
}
