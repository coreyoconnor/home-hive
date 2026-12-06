{
  config,
  lib,
  pkgs,
  ...
}:
with lib; {
  options.services.deeptutor.enable = mkEnableOption "the DeepTutor container";

  config = mkIf config.services.deeptutor.enable {
    users.groups.deeptutor = {};
    users.users.deeptutor = {
      isSystemUser = true;
      uid = 989;
      group = "deeptutor";
      home = "/var/lib/deeptutor";
      # required for net tun access by podman
      extraGroups = [ "users" ];
      linger = true;
      autoSubUidGidRange = true;
    };

    systemd.tmpfiles.rules = [
      "d /var/lib/deeptutor 0700 deeptutor deeptutor -"
    ];

    systemd.services.deeptutor-prepare = {
      requiredBy = ["deeptutor.service"];
      before = ["deeptutor.service"];
      unitConfig.RequiresMountsFor = ["/mnt/storage/deeptutor"];
      serviceConfig.Type = "oneshot";
      script = ''
        install -d -m 0700 -o deeptutor -g deeptutor \
          /mnt/storage/deeptutor/data \
          /mnt/storage/deeptutor/data/user \
          /mnt/storage/deeptutor/data/user/settings \
          /mnt/storage/deeptutor/workspace \
          /mnt/storage/deeptutor/workspace/outputs
      '';
    };

    virtualisation.oci-containers.containers.deeptutor = {
      image = "ghcr.io/hkuds/deeptutor:1.7.5";
      serviceName = "deeptutor";
      podman.user = "deeptutor";
      user = "1000:1000";
      ports = ["3782:3782"];
      volumes = [
        "/mnt/storage/deeptutor/data:/app/data"
        "/mnt/storage/deeptutor/workspace:/workspace"
      ];
      environment = {
        DEEPTUTOR_WORKSPACE_ROOT = "/workspace";
        DEEPTUTOR_WORKSPACE_ALLOWED_ROOTS = "/workspace";
      };
      extraOptions = ["--userns=keep-id:uid=1000,gid=1000"];
      devices = [ "/dev/net/tun:rw" ];
    };

    systemd.services.deeptutor.unitConfig.RequiresMountsFor = ["/mnt/storage/deeptutor"];
    systemd.services.deeptutor.preStart = ''
      settings=/mnt/storage/deeptutor/data/user/settings
      if [ ! -e "$settings/auth.json" ]; then
        printf '%s\n' '{"enabled":true}' > "$settings/auth.json"
      fi
      if [ ! -e "$settings/system.json" ]; then
        printf '%s\n' '{"sandbox_allow_subprocess":false}' > "$settings/system.json"
      fi
      ${pkgs.jq}/bin/jq -e '.enabled == true' "$settings/auth.json" > /dev/null
    '';
  };
}
