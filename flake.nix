{
  description = "Minimal NixOS dotfiles for easy deployable hosts";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";
    nixos-hardware.inputs.nixpkgs.follows = "nixpkgs";

    eacnix = {
      url = "github:samos667/eacnix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    delta = {
      url = "github:zed-industries/delta-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, nixos-hardware, eacnix, delta, ... }:
    let
      shared = {
        username = "quesadx";
        userDescription = "Matteo Quesada";
        timeZone = "America/Costa_Rica";
        locale = "en_US.UTF-8";
        regionalLocale = "es_CR.UTF-8";
      };

      mkHost = name: hostModule: nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit shared nixos-hardware;
          host = name;
          delta = delta.packages.x86_64-linux.delta;
        };
        modules = [
          home-manager.nixosModules.home-manager
          eacnix.nixosModules.default
          ./modules/system.nix
          hostModule
        ];
      };
    in
    {
      nixosConfigurations = {
        i5-9400-desktop = mkHost "i5-9400-desktop" ./hosts/i5-9400-desktop.nix;
        thinkpad-x13-gen2 = mkHost "thinkpad-x13-gen2" ./hosts/thinkpad-x13-gen2.nix;
        hp-445-g10 = mkHost "hp-445-g10" ./hosts/hp-445-g10.nix;
      };
    };
}
