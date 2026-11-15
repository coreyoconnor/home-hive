{
  config,
  pkgs,
  nixpkgs-unstable,
  lib,
  ...
}:
with lib; let
  nixpkgs-unstable-pkgs = config.nixpkgs-unstable.pkgs;
in {
  options.services.standard-sql-server = {
    enable = mkOption {
      default = config.services.house-manager.enable;
      example = true;
      type = with types; bool;
    };
  };

  config = mkIf config.services.standard-sql-server.enable {
    services.postgresql = {
      dataDir = "/var/lib/postgresql/16";
      enable = true;
      enableTCPIP = false;
      settings.listen_addresses = mkForce "";
      enableJIT = true;
      ensureDatabases = ["hass"];
      ensureUsers = [
        {
          name = "hass";
          ensureDBOwnership = true;
        }
      ];
      package = pkgs.postgresql_16;
    };

    systemd.services.postgresql.serviceConfig.TimeoutSec = lib.mkOverride 10 666;
  };
}
