{
  description = "NixOS + Hyprland сборка 2026";
  
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    hyprland.url = "github:hyprwm/Hyprland";
    home-manager.url = "github:nix-community/home-manager";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
  };
  
  nixConfig = {
    extra-substituters = [ "https://hyprland.cachix.org" ];
    extra-trusted-public-keys = [ "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=" ];
  };
  
  outputs = { self, nixpkgs, hyprland, home-manager, nixos-hardware, ... }@inputs: {
    # Конфигурации NixOS
    nixosConfigurations = {
      honor = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./hosts/common/configuration.nix
          ./hosts/honor-magicbook
          hyprland.nixosModules.default
          home-manager.nixosModules.home-manager
          ./modules/base/core-packages.nix
          ./modules/desktop/hyprland.nix
        ];
      };
    };
    
    # Dev shell для разработки конфига
    devShells.x86_64-linux.default = nixpkgs.legacyPackages.x86_64-linux.mkShell {
      packages = [ nixfmt-rfc-style statix deadnix nil ];
    };
  };
}