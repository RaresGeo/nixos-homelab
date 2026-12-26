{ config, pkgs, lib, ... }:
{
  # Enables mDNS (.local) resolution and service publishing
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    settings.publish = {
      disable-publishing = false;
      publish-addresses = true;
      publish-workstation = true;
      publish-domain = true;
    };
  };
}

