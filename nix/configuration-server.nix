{ pkgs, inputs, ... }:
{
  imports = [
    inputs.disko.nixosModules.disko
    ./hardware/hardware-configuration-server.nix
    ./disks/disks-server.nix
    ./linux/base.nix
    ./server/hermes.nix
    ./server/home-assistant.nix
  ];

  nix.settings.trusted-users = [ "roy" "root" ];

  boot.loader.systemd-boot.enable = true;

  networking = {
    hostName = "server";
    firewall = {
      interfaces.tailscale0.allowedTCPPorts = [ 8123 ];
      extraCommands = ''
        iptables -w -A nixos-fw -p tcp -s 192.168.1.0/24 \
          --dport 8123 -j nixos-fw-accept
      '';
    };
  };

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

  environment.systemPackages = with pkgs; [
    dix
  ];

  virtualisation.docker.enable = true;

  system.stateVersion = "25.11";
}
