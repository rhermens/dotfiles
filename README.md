# Dotfiles

Nix configuration

## Hosts

- `omen` — NixOS (`x86_64-linux`)
- `msi` — NixOS (`x86_64-linux`)
- `server` — NixOS (`x86_64-linux`)
- `MBP-Roy` — macOS with nix-darwin (`aarch64-darwin`)

## Apply

```sh
# NixOS (use .#msi on msi)
sudo nixos-rebuild switch --flake .#omen

# macOS
sudo darwin-rebuild switch --flake .#MBP-Roy
```

### Remote server

```sh
nixos-rebuild switch \
  --flake .#server \
  --target-host roy@server \
  --sudo
```

### Private web services

Connect from the home LAN (`192.168.1.0/24`) or Tailscale. Use LAN DNS or MagicDNS to resolve `server`.
Leave port `8123` unforwarded on the router.

- [Home Assistant](http://server:8123): Update the companion app to use this URL.

## Cleanup

On NixOS, delete old generations and collect unused store paths:

```sh
sudo nix-collect-garbage -d
```

> These files are tailored to my machines. Review the configuration before using it elsewhere.
