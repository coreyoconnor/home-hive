{
  options,
  pkgs,
  lib,
  ...
}:
with lib; {
  config = {
    services.resolved = {
      enable = true;
      settings.Resolve = {
        DNSSEC = true;
        DNSOverTLS = true;
        MulticastDNS = "no";
        LLMNR = "resolve";
      };
    };

    networking.firewall = {
      allowedUDPPorts = [5353];
    };

    services.avahi = {
      enable = true;
      nssmdns4 = false;
      nssmdns6 = false;
      settings.publish = {
        "disable-publishing" = false;
        "publish-addresses" = true;
        "publish-domain" = true;
        "publish-workstation" = true;
        "disable-user-service-publishing" = false;
      };
    };

    # Keep the NSS library without Avahi's automatic NOTFOUND=return entry.
    system.nssModules = [pkgs.nssmdns];
    # Allow .local lookups to fall through to resolved, files, and dns.
    system.nssDatabases.hosts = lib.mkOrder 100 [ "mdns_minimal" ];
  };
}
