{ config, lib, ... }:

let
  domain = config.services.homelab.domain;
  cfg = config.services.immich;
  libraryDir = "${cfg.mediaLocation}/library";
  ownedDir = {
    inherit (cfg) user group;
    mode = "0750";
  };
in
{
  imports = [ ./virtualhost.nix ];

  services.immich = {
    enable = true;
    host = "127.0.0.1";

    # Shared with copyparty's user, so each can read the other's files:
    # copyparty shows the library, and copyparty folders can be added to
    # Immich as external libraries
    group = "users";

    # Setting this makes the system settings read-only in the web interface
    settings = {
      server.externalDomain = "https://immich.${domain}";

      # Without a template, originals are stored under random UUID names,
      # which makes them useless to browse from copyparty
      storageTemplate = {
        enabled = true;
        template = "{{y}}/{{y}}-{{MM}}-{{dd}}/{{filename}}";
      };
    };
  };

  # Upstream keeps everything private to the immich user (0700, umask 0077).
  # Open it up to the group, read-only.
  systemd.services.immich-server.serviceConfig = {
    UMask = lib.mkForce "0027";
    StateDirectoryMode = "0750";
  };
  systemd.tmpfiles.settings.immich = {
    "${cfg.mediaLocation}" = lib.mkForce { d = ownedDir; };
    # Has to exist before copyparty binds it
    "${libraryDir}".d = ownedDir;
  };

  # Originals only: the rest is thumbnails, transcodes and database dumps.
  # Read-only, as Immich loses track of files changed behind its back.
  services.copyparty.volumes."/immich" = {
    path = libraryDir;
    access.r = map (a: a.username) config.services.fileserver.accounts;
  };
}
