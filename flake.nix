{
  description = "SCarisey's dotfiles";

  inputs = {
    # Determinate Nix
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/*";
    nixpkgs-master.url = "https://flakehub.com/f/NixOS/nixpkgs/0.1";

    # Home manager
    home-manager.url = "https://flakehub.com/f/nix-community/home-manager/0.2611.*";

    #For secrets encryption
    sops-nix.url = "github:Mic92/sops-nix";

    #Android SDK
    android-nixpkgs.url = "github:tadfisher/android-nixpkgs";

    #ghostty terminal
    ghostty.url = "github:ghostty-org/ghostty";

    #tuios multiplexer
    tuios.url = "github:Gaurav-Gosain/tuios";

    # Mistral Vibe
    mistral-vibe.url = "github:mistralai/mistral-vibe";

    #Homelabe separate module
    homelab-nix.url = "github:scarisey/homelab-nix/feat/26_11";

    #MicroVMs
    microvm = {
      url = "github:microvm-nix/microvm.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
    };

    #Opencode
    opencode.url = "github:anomalyco/opencode/v2.2.4";

    #Pull based deployments
    pullix.url = "github:scarisey/pullix";

    #Private vault - change for your own when fork
    private-vault = {
      url = "github:scarisey/vault";
    };

    private-modules = {
      url = "github:scarisey/private-nix-modules";
    };

    #harness custom tooling
    harness-jail.url = "github:scarisey/harness-jail";
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    android-nixpkgs,
    ...
  } @ inputs: let
    inherit (self) outputs;
    forAllSystems = nixpkgs.lib.genAttrs [
      "x86_64-linux"
    ];
    lib' = import ./lib {lib = nixpkgs.lib;};
    forHosts = lib'.forHosts ./nixos;
    forUsers = lib'.forUsers ./home-manager;
    overlaysFlake = import ./overlays {inherit inputs;};
    overlays = builtins.attrValues overlaysFlake;
    rev = builtins.tryEval (self.rev or self.dirtyRev or self.dirtyShortRev);
    flakeRev =
      if rev.success
      then rev.value
      else "unknown"; #inspect current flake revision from the system
  in {
    inherit lib';
    lib = nixpkgs.lib;

    overlays = overlaysFlake;
    templates = {
      devshell = {
        path = ./templates/devshell;
        description = "Development shell for running non-Nix software";
      };
    };

    packages = forAllSystems (
      system: let
        pkgs = import nixpkgs {inherit system overlays;};
      in
        import ./pkgs {inherit pkgs;}
        // {
          default = home-manager.packages.${system}.default;
        }
    );

    nixosModules = import ./modules/nixos;
    homeManagerModules = import ./modules/home-manager;

    nixosConfigurations = forHosts (
      path:
        nixpkgs.lib.nixosSystem {
          specialArgs = {inherit inputs outputs overlays flakeRev;};
          modules = [path];
        }
    );

    homeConfigurations = forUsers (
      {
        user,
        system,
        path,
      }:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            inherit system;
            overlays = overlays ++ [android-nixpkgs.overlays.default];
          };
          extraSpecialArgs = {inherit inputs outputs;};
          modules = [path];
        }
    );

    formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.alejandra);
  };

  nixConfig = {
    extra-substituters = [
      "https://ghostty.cachix.org?priority=20"
      "https://nix-community.cachix.org?priority=31"
      "https://scarisey-public.cachix.org?priority=32"
    ];
    extra-trusted-public-keys = [
      "scarisey-public.cachix.org-1:kabqlCM0Wwd3iOh+C62WQg7vUO7vX3JbKKraSmxr2n8="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "ghostty.cachix.org-1:QB389yTa6gTyneehvqG58y0WnHjQOqgnA+wBnpWWxns="
    ];
  };
}
