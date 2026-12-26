{ config, lib, pkgs, ... }:

let
  cfg = config.services.fileserver;
in
{
  services.copyparty = {
    enable = true;
    user = "daniel";
    group = "users";

    settings = {
      i = "127.0.0.1";
      p = 3923;
      no-reload = true;
      hist = "/var/cache/copyparty";
      xf-proto = "X-Forwarded-Proto";
      xf-host = "X-Forwarded-Host";
      xff-src = "lan";
      rproxy = -1;
    };

    # Switch to files outside the repo, as these passwords end up in the NixOS store
    accounts = lib.listToAttrs (map (a: lib.nameValuePair a.username {
      passwordFile = "${pkgs.writeText "copyparty-password" a.password}";
    }) cfg.accounts);

    volumes."/" = {
      path = cfg.dataDir;
      access.rwdma = map (a: a.username) cfg.accounts;
    };
  };

  # Upstream keeps the state dir and uploads private to the service user.
  # Let the users group read them, as other services share these files.
  systemd.services.copyparty.serviceConfig = {
    StateDirectoryMode = lib.mkForce "0750";
    UMask = lib.mkForce "0027";
    Restart = "on-failure";
    RestartSec = 10;
  };

  # Upstream creates every volume's directory as its own; other volumes belong
  # to the services that add them
  systemd.tmpfiles.settings.copyparty = lib.mkForce {
    ${cfg.dataDir}.d = {
      user = "daniel";
      group = "users";
      mode = "0750";
    };
  };
}
