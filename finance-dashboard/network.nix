{ config, ... }:
let
  podman = config.virtualisation.podman.package;
in
{
  # The new frontend calls the backend server-side, by container name, over this network
  # rather than through the host's nginx.
  systemd.services.podman-network-finance = {
    description = "Create podman network for finance";
    after = [ "podman.service" ];
    requires = [ "podman.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "/bin/sh -c '${podman}/bin/podman network create finance || true'";
    };
  };
}
