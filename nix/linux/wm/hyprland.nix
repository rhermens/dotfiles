{ pkgs, ... }:
{
  programs = {
    hyprland = {
      enable = true;
      portalPackage = pkgs.xdg-desktop-portal-hyprland;
      withUWSM = true;
    };
    noctalia = {
      enable = true;
      recommendedServices.enable = true;
    };
    hyprlock.enable = false;
  };

  environment.systemPackages = with pkgs; [
    capitaine-cursors
    hyprshutdown
    hyprpolkitagent
    nautilus
    seahorse
    hyprpwcenter
    grim
  ];

  services = {
    gvfs.enable = true;
    gnome.gnome-keyring.enable = true;
    hypridle.enable = true;
    greetd = {
      enable = true;
      useTextGreeter = true;
      settings = {
        default_session = {
          command = "${pkgs.tuigreet}/bin/tuigreet --time --theme 'border=#292e42;text=#c0caf5;prompt=#c0caf5;time=#7aa2f7;action=#c0caf5;button=#292e42;container=#1a1b26;input=#c0caf5' --cmd 'uwsm start hyprland-uwsm.desktop'";
          user = "greeter";
        };
      };
    };
  };

  security.pam.services.greetd.enableGnomeKeyring = true;

  security.polkit = {
    enable = true;
  };

  home-manager.users.roy = { config, ... }: {
    home.file = {
      ".config/hypr".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/wm/.config/hypr";
      ".config/noctalia".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/wm/.config/noctalia";
    };
  };
}
