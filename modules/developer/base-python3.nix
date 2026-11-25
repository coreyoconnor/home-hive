{
  config,
  pkgs,
  lib,
  nixpkgs-unstable,
  ...
}:
with lib; let
  cfg = config.developer-base;
in {
  config = mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      python3
    ];
  };
}
