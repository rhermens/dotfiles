{ lib, pkgs, ... }:

let
  settings = {
    PasswordAuthentication = false;
    AllowUsers = [ "roy" ];
    PermitRootLogin = "no";
  };
in
{
  services.openssh = {
    enable = true;
  } // (if pkgs.stdenv.hostPlatform.isDarwin then {
    extraConfig = ''
      PasswordAuthentication ${lib.boolToYesNo settings.PasswordAuthentication}
      AllowUsers ${lib.concatStringsSep " " settings.AllowUsers}
      PermitRootLogin ${settings.PermitRootLogin}
    '';
  } else {
    openFirewall = true;
    inherit settings;
  });

  users.users.roy.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG5ZGucs7n4jsJNHLfdj96oq565qVXZeB1QW8/fvFQM7"
  ];
}
