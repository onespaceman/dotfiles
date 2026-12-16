{
  description = "My Nixos";
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix.url = "github:ryantm/agenix";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs = {
    self,
    nixpkgs,
    nixos-wsl,
    agenix,
    home-manager,
    plasma-manager,
    ...
  }: let
    commonModules = [
      agenix.nixosModules.default
      home-manager.nixosModules.home-manager
      {home-manager.sharedModules = [agenix.homeManagerModules.default];}
      ./nix
    ];
  in {
    nixosConfigurations = {
      mothership = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = commonModules ++ [./nix/mothership];
      };
      ship = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules =
          commonModules
          ++ [
            {home-manager.sharedModules = [plasma-manager.homeModules.plasma-manager];}
            ./nix/ship
          ];
      };
      wsl = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules =
          commonModules
          ++ [
            nixos-wsl.nixosModules.home-manager
            {
              wsl = {
                enable = true;
                defaultUser = "spaceman";
                wslConf.interop.appendWindowsPath = false;
              };
              networking.hostName = "wsl";
            }
          ];
      };
    };
  };
}
