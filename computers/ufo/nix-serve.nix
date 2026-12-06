{
  config,
  lib,
  pkgs,
  ...
}:
with lib; {
  config = {
    services.nix-serve = {
      enable = true;
      package = pkgs.nix-serve-ng;
      secretKeyFile = "/etc/nix/ufo-1.sec";

      listenSockets = [
        "192.168.88.4:4999"
      ];
    };
  };
}

