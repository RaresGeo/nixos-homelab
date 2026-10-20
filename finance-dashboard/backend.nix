{ config, ... }:

let
  cfg = config.services.finance;
in
{
  virtualisation.oci-containers.containers.finance-backend = {
    image = cfg.backendImage;
    pull = "newer";
    autoStart = true;

    volumes = [
      "${cfg.dataDir}:/data"
    ];
    environmentFiles = [ cfg.environmentFile ];
    environment = {
      DB_PATH = "/data/finance.db";
      CORS_ORIGIN = cfg.corsOrigin;
    };
    ports = [ "127.0.0.1:${toString cfg.port}:8000" ];
    extraOptions = [
      # Reachable as finance-backend from the new frontend's server
      "--network=finance"
    ];

    labels = {
      "io.containers.autoupdate" = "registry";
    };
  };

  systemd.services.podman-finance-backend = {
    after = [ "podman-network-finance.service" ];
    requires = [ "podman-network-finance.service" ];
  };
}
