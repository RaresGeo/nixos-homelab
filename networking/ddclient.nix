{config, ...}:

let 
  cfg = config.services.homelab;
  secretsFile = "/run/ddclient-secrets";
in
{
  # deSEC speaks the dyndns2 protocol: https://desec.readthedocs.io/en/latest/dyndns/update-api.html
  services.ddclient = {
    enable = true;
    protocol = "dyndns2";
    server = "update.dedyn.io";
    username = cfg.domain;
    inherit secretsFile;
    domains = [ "${cfg.domain}" ];
    interval = "5min";
    # There's no public IPv6, and looking for one only delays every run
    usev6 = "";
  };

  # The token file is shared with lego, which wants DESEC_TOKEN=<token>
  systemd.services.ddclient-secrets = {
    description = "Convert the deSEC token file for ddclient";
    before = [ "ddclient.service" ];
    requiredBy = [ "ddclient.service" ];
    serviceConfig = {
      Type = "oneshot";
      UMask = "0077";
    };
    script = ''
      token=$(sed -n 's/^DESEC_TOKEN=//p' ${toString cfg.desecTokenFile} | tr -d "\"'")
      [ -n "$token" ] || { echo "no DESEC_TOKEN in ${toString cfg.desecTokenFile}" >&2; exit 1; }
      echo "password=$token" > ${secretsFile}
    '';
  };
}
