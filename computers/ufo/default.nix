{
  config,
  lib,
  pkgs,
  nixos-hardware,
  ...
}:
with lib; {
  imports = [
    ../../domains/primary
    ./boot.nix
    ./filesystems.nix
    ./memory.nix
    ./network.nix
    ./vga-monitor.nix
    nixos-hardware.nixosModules.supermicro
    nixos-hardware.nixosModules.common-cpu-intel
  ];
  config = {
    system.stateVersion = "23.11";

    developer-base.enable = true;
    semi-active-av.enable = true;

    hardware.bluetooth.enable = true;
    services.foreign-binary-emulation.enable = true;

    services.fail2ban = {
      enable = true;

      bantime-increment = {
        enable = true;
        maxtime = "200h";
      };
    };

    services.openssh.settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };

    security.sudo.wheelNeedsPassword = mkForce true;

    services.hw-rand.enable = false;

    services.keybase.enable = true;

    services.nix-serve = {
      enable = true;
      secretKeyFile = "/etc/nix/ufo-1.sec";
    };

    services.house-manager.enable = true;
    services.deeptutor.enable = true;

    networking.firewall.interfaces.enp179s0.allowedTCPPorts = [3782];

    nix = {
      extraOptions = ''
        keep-outputs = true
        secret-key-files = /etc/nix/ufo-1.sec
      '';
      settings = {
        cores = 8;
        max-jobs = 2;
      };
    };

    ufo-k8s.enable = false;
    virt-host.enable = true;
    virtualisation.containers.enable = true;
  };
}
