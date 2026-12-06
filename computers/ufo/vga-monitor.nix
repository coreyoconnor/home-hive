{
  config,
  lib,
  pkgs,
  ...
}:
with lib; {
  config = {
    services.kmscon.config = {
      no-switchvt = true;
    };
  };
}
