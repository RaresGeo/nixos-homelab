{ config, ... }:

let
  cfg = config.services.finance;
in
{
  # The SvelteKit dashboard (new_frontend). Unlike the React SPA it is a Node server: its
  # pages load data server-side and proxy /api/ themselves, holding the token in an
  # httpOnly cookie, so the host nginx only forwards everything to it.
  virtualisation.oci-containers.containers.finance-new-frontend = {
    image = cfg.newFrontendImage;
    pull = "newer";
    autoStart = true;

    environment = {
      BACKEND_URL = "http://finance-backend:8000/api/v1";
      # SvelteKit's CSRF check compares form posts against this
      ORIGIN = "https://${cfg.newFrontendHost}";
    };
    # The node server listens on 3000 inside the container
    ports = [ "127.0.0.1:${toString cfg.newFrontendPort}:3000" ];
    extraOptions = [
      "--network=finance"
    ];

    labels = {
      "io.containers.autoupdate" = "registry";
    };
  };

  systemd.services.podman-finance-new-frontend = {
    after = [ "podman-network-finance.service" "podman-finance-backend.service" ];
    requires = [ "podman-network-finance.service" ];
  };
}
