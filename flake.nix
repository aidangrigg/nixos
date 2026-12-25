{
  description = "Your new nix config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, nixpkgs-unstable, home-manager, ... } @ inputs:
    let
      inherit (self) outputs;
      pkgs-unstable = nixpkgs-unstable.legacyPackages.x86_64-linux;
    in {
      overlays = import ./overlays {inherit inputs;};

      nixosConfigurations = {
        malzeno = nixpkgs.lib.nixosSystem {
          specialArgs = {inherit inputs outputs;};
          modules = [
            ./hosts/malzeno/configuration.nix
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs = {inherit inputs outputs pkgs-unstable;};
              home-manager.users = {
                aidan.imports = [
                  ./home/aidan.nix
                  ./home/common/desktop/xmonad
                  ./home/common/desktop/common/optional/qmk.nix
                  ./home/common/desktop/common/optional/gamedev.nix
                  ./home/common/desktop/common/optional/image-editing.nix
                  ./home/common/desktop/common/optional/latex.nix
                  ./home/common/desktop/common/optional/logitech.nix
                  ./home/common/desktop/common/optional/modelling.nix
                  ./home/common/desktop/common/optional/office.nix
                  ./home/common/desktop/common/optional/qmk.nix
                  ./home/common/desktop/common/optional/video-editing.nix

                  ./home/common/emacs
                  ./home/common/gaming
                  ./home/common/music
                  {
                    # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
                    home.stateVersion = "24.05";
                  }
                ];

                work.imports = [
                  ./home/work.nix

                  ./home/common/desktop/xmonad
                  ./home/common/desktop/common/optional/qmk.nix
                  ./home/common/desktop/common/optional/image-editing.nix
                  ./home/common/desktop/common/optional/latex.nix
                  ./home/common/desktop/common/optional/office.nix

                  ./home/common/emacs
                  {
                    # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
                    home.stateVersion = "24.05";
                  }
                ];
              };
            }
          ];
        };

        rathian = nixpkgs.lib.nixosSystem {
          specialArgs = {inherit inputs outputs;};
          modules = [
            ./hosts/rathian/configuration.nix
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.extraSpecialArgs = {inherit inputs outputs pkgs-unstable;};
              home-manager.users = {
                aidan.imports = [
                  ./home/aidan.nix
                  ./home/common/desktop/xmonad
                  ./home/common/desktop/common/optional/image-editing.nix
                  ./home/common/desktop/common/optional/latex.nix
                  ./home/common/desktop/common/optional/office.nix

                  ./home/common/emacs
                  {
                    # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
                    home.stateVersion = "24.05";
                  }
                ];
              };
            }
          ];
        };

        dodogama = nixpkgs.lib.nixosSystem {
          specialArgs = {inherit inputs outputs;};
          modules = [
            ./hosts/dodogama/configuration.nix
          ];
        };
      };

      homeConfigurations = {
        work-ubuntu = home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          extraSpecialArgs = {inherit inputs outputs pkgs-unstable;};
          modules = [
            ./home/aidan.nix
            ./home/common/emacs
            {
              home.stateVersion = "26.05";
            }
          ];
        };
      };
    };
}
