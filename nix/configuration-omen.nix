# Edit this configuration file to define what should be installed on

# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ pkgs, lib, inputs, ... }:
{
  imports =
    [
      inputs.home-manager.nixosModules.home-manager
      inputs.sops-nix.nixosModules.sops
      inputs.hp-tracerled.nixosModules.default
      inputs.lanzaboote.nixosModules.lanzaboote
      inputs.git-watch.nixosModules.default
      # Include the results of the hardware scan.
      ./hardware/hardware-configuration-omen.nix
      ./linux/filesystem.nix
      ./linux/lang.nix
      ./linux/bluetooth.nix
      ./linux/secure-boot.nix
      ./linux/wine.nix
      ./linux/wm/hyprland.nix
      ./x/security.nix
      ./x/sshd.nix
      ./x/tailscale.nix
      ./x/nix.nix
    ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    users.roy = {
      imports = [
        ./home-core.nix
        ./home/terminal.nix
        ./home/ai.nix
        ./home/fs.nix
        ./home/development.nix
        ./home/notes.nix
        ./home/media-editing.nix
        ./home/office.nix
      ];
    };
  };

  # Allow unfree packages
  nixpkgs = {
    hostPlatform = "x86_64-linux";
    config = {
      allowUnfree = true;
      cudaSupport = true;
    };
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
  };

  # Bootloader.
  boot = {
    loader = {
      systemd-boot.enable = lib.mkForce false;
      efi.canTouchEfiVariables = true;
    };
    kernelParams = [ "nvidia.NVreg_PreserveVideoMemoryAllocations=1" ];
  };

  networking = {
    hostName = "omen"; # Define your hostname.
    # Enable networking
    networkmanager.enable = true;
    # Allow Chromecast discovery over multicast DNS. Cast connections use
    # outbound TCP, which the stateful firewall already permits.
    firewall.allowedUDPPorts = [ 5353 ];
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

  hardware = {
    graphics.enable = true;
    nvidia = {
      modesetting.enable = true;
      powerManagement.enable = true;
      powerManagement.finegrained = false;
      nvidiaSettings = true;
    };
    xpadneo.enable = true;
  };

  security.rtkit.enable = true;
  services = {
    hp-tracerled = {
      enable = true;
      color = "FFFFFF";
      mode = "static";
      speed = 1;
    };
    xserver = {
      enable = true;
      videoDrivers = [ "nvidia" ];
      xkb = {
        layout = "us";
        variant = "";
      };
    };
    printing.enable = true;
    # Enable sound with pipewire.
    pulseaudio.enable = false;
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber = {
        enable = true;
        extraConfig = {
          "51-swap-lr" = {
            "monitor.alsa.rules" = [
              {
                matches = [
                  {
                    "node.name" = "~alsa_output.*";
                  }
                ];
                actions.update-props = {
                  "audio.position" = [ "FR" "FL" ];
                  "session.suspend-timeout-seconds" = 0;
                };
              }
            ];
          };
        };
      };
    };
    hardware.openrgb.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.roy = {
    isNormalUser = true;
    description = "Roy";
    extraGroups = [ "networkmanager" "wheel" "docker" "dialout" ];
    shell = pkgs.zsh;
  };
  users.extraGroups.vboxusers.members = [ "roy" ];

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    neovim
    git
    git-lfs
    unzip
    wget
    wl-clipboard
    playerctl
    vlc
    transmission_4-qt
    lsof
    gnome-disk-utility
    inputs.exiled-exchange-2.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  programs = {
    nix-ld.enable = true;
    zsh.enable = true;
    steam = {
      enable = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
    };
    bazecor = {
      enable = true;
      package = pkgs.symlinkJoin {
        name = "bazecor-xwayland";
        paths = [ pkgs.bazecor ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram $out/bin/bazecor --add-flags "--ozone-platform=x11"
        '';
      };
    };
  };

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
