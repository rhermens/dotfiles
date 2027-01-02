{ pkgs, inputs, ... }:
{
  imports = [
    inputs.git-watch.nixosModules.default
    ./hardware/hardware-configuration-msi.nix
    ./linux/base.nix
    ./linux/filesystem.nix
    ./linux/lang.nix
    ./linux/wm/gnome.nix
  ];

  nixpkgs.config.cudaSupport = true;

  # Keep the bootloader aligned with the existing NixOS-boot EFI entry.
  boot = {
    loader.grub = {
      enable = true;
      efiSupport = true;
      device = "nodev";
    };
    kernelParams = [ ];
  };

  networking.hostName = "msi";

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = false;
    nvidiaSettings = true;
  };

  security.rtkit.enable = true;
  services = {
    xserver = {
      enable = true;
      videoDrivers = [ "nvidia" ];
      xkb = {
        layout = "us";
        variant = "";
      };
    };
    pulseaudio.enable = false;
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber = {
        enable = true;
      };
    };
  };

  home-manager.users.roy.imports = [
    ./home/terminal.nix
    ./home/ai.nix
  ];

  environment.systemPackages = with pkgs; [
    wl-clipboard
    playerctl
    vlc
    transmission_4-qt
    brightnessctl
  ];

  programs.steam.enable = true;

  virtualisation.docker.enable = false;

  system.stateVersion = "25.11";
}
