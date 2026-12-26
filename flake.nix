{
  description = "Homelab NixOS modules";

  # Usage, from the server's own flake:
  #
  #   inputs.homelab.url = "git+file:///path/to/nixos-homelab";
  #
  #   outputs = { homelab, ... }: {
  #     nixosConfigurations.<host> = homelab.inputs.nixpkgs.lib.nixosSystem {
  #       modules = [ ./configuration.nix homelab.nixosModules.default ];
  #     };
  #   };
  #
  # Taking nixpkgs from here makes this repo's flake.lock the one that counts.
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    copyparty = {
      url = "github:9001/copyparty";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { copyparty, ... }: {
    nixosModules.default = {
      imports = [
        ./modules.nix
        copyparty.nixosModules.default
      ];
      nixpkgs.overlays = [ copyparty.overlays.default ];
    };
  };
}
