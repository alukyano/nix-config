{
  description = "Nixos alukyano global config flake for fershiedene hosts";
 
 # the nixConfig here only affects the flake itself, not the system configuration!
  # nixConfig = {
  #   # substituers will be appended to the default substituters when fetching packages
  #   # nix com    extra-substituters = [munity's cache server
  #   extra-substituters = [
  #     "https://nix-community.cachix.org"
  #   ];
  #   extra-trusted-public-keys = [
  #     "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
  #   ];

  # };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    hermes-agent.url = "github:NousResearch/hermes-agent";
    
    home-manager = {
       url = "github:nix-community/home-manager/release-26.05";
       inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

     #nixai.url = "github:olafkfreund/nix-ai-help";
  };

outputs = inputs @ {
    self,
    nixpkgs,
    nixpkgs-unstable,
    home-manager,
    sops-nix,
    hermes-agent,
    ...
  }: {
    nixosConfigurations = {
      buldozer = let
        username = "alukyano";
        desktop = "xfce";
        pkgs-unstable = import nixpkgs-unstable {
          system = "x86_64-linux";
          config = {
            allowUnfree = true;
          };  
          overlays = [ (import ./overlays/buldozer/llama-cpp.nix) ];
          #overlays = [ (import ./overlays/buldozer.nix) (import ./overlays/seppia.nix) ];
        };

        #specialArgs = {inherit pkgs-unstable llm-agents username desktop;};
        specialArgs = {inherit pkgs-unstable username desktop inputs;};
      in
        nixpkgs.lib.nixosSystem {
          inherit specialArgs;
          system = "x86_64-linux";

          modules = [
            ./hosts/buldozer
            ./users/${username}/nixos.nix
            "${nixpkgs-unstable}/nixos/modules/services/networking/zapret2.nix"

            sops-nix.nixosModules.sops
            hermes-agent.nixosModules.default
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;

              home-manager.extraSpecialArgs = inputs // specialArgs;
              home-manager.users.${username} = import ./users/${username}/home.nix;
            }
          ];
        };

      msc-xalukyano = let
        username = "alukyano";
        desktop = "gnome";
        pkgs-unstable = import nixpkgs-unstable {
          system = "x86_64-linux";
          config = {
            allowUnfree = true;
          };
          overlays = [ (import ./overlays/desktop/llama-swap.nix)
                       (import ./overlays/desktop/stable-diffusion-cpp.nix)
                       (import ./overlays/common/beellama-cpp.nix)
                       (import ./overlays/common/llama-cpp.nix)
                       (import ./overlays/common/tela.nix)
                       (import ./overlays/common/seppia.nix)
                       (import ./overlays/common/seppia-tc.nix)
                       #(import ./overlays/desktop/civ.nix)
           ]; 
        };            
        specialArgs = {inherit username desktop pkgs-unstable inputs;};
      in
        nixpkgs.lib.nixosSystem {
          inherit specialArgs;
          system = "x86_64-linux";

          modules = [
            #sops-nix.nixosModules.sops
            #hermes-agent.nixosModules.default

            ./hosts/msc-xalukyano
            ./users/${username}/nixos.nix

            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;

              home-manager.extraSpecialArgs = inputs // specialArgs;
              home-manager.users.${username} = import ./users/${username}/home.nix;
            }
          ];
        };


      saturn = let
        username = "alukyano";
        desktop = "gnome";
        pkgs-unstable = import nixpkgs-unstable {
          system = "x86_64-linux";
          config = {
            allowUnfree = true;
          };
          overlays = [(import ./overlays/desktop/llama-swap.nix)
                      #(import ./overlays/desktop/stable-diffusion-cpp.nix)
                      (import ./overlays/common/beellama-cpp.nix)
                      (import ./overlays/common/llama-cpp.nix)
                      (import ./overlays/common/tela.nix)
                      (import ./overlays/common/seppia.nix)
                      (import ./overlays/common/seppia-tc.nix)            
                       #(import ./overlays/desktop/civ.nix)
           ]; 
        };            
        specialArgs = {inherit username desktop pkgs-unstable inputs;};
      in
        nixpkgs.lib.nixosSystem {
          inherit specialArgs;
          system = "x86_64-linux";

          modules = [
            #sops-nix.nixosModules.sops
            #hermes-agent.nixosModules.default

            ./hosts/saturn
            ./users/${username}/nixos.nix

            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;

              home-manager.extraSpecialArgs = inputs // specialArgs;
              home-manager.users.${username} = import ./users/${username}/home.nix;
            }
          ];
        };

      sputnik = let
        username = "alukyano";
        desktop = "gnome";
        pkgs-unstable = import nixpkgs-unstable {
          system = "x86_64-linux";
          config = {
            allowUnfree = true;
          };
          inherit specialArgs;
          overlays = [ 
                       (import ./overlays/sputnik/stable-diffusion-cpp.nix)
                       (import ./overlays/common/beellama-cpp.nix)
                       (import ./overlays/common/llama-cpp.nix)
                       (import ./overlays/common/tela.nix)
                       (import ./overlays/common/seppia.nix)
                       (import ./overlays/common/seppia-tc.nix)
                       #(import ./overlays/sputnik/civ.nix)
           ]; 
        };            
        specialArgs = {inherit username desktop pkgs-unstable inputs;};
      in
        nixpkgs.lib.nixosSystem {
          inherit specialArgs;
          system = "x86_64-linux";

          modules = [
            sops-nix.nixosModules.sops
            hermes-agent.nixosModules.default
            ./hosts/sputnik
            ./users/${username}/nixos.nix

            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;

              home-manager.extraSpecialArgs = inputs // specialArgs;
              home-manager.users.${username} = import ./users/${username}/home.nix;
            }
          ];
        };

      moon = let
        username = "alukyano";
        desktop = "gnome";
        pkgs-unstable = import nixpkgs-unstable {
          system = "x86_64-linux";
          config = {
            allowUnfree = true;
          };
          overlays = [ (import ./overlays/moon/ik-llama-cpp.nix)
                       (import ./overlays/moon/llama-cpp.nix)
                       (import ./overlays/moon/stable-diffusion-cpp.nix)
                       (import ./overlays/moon/civ.nix)
          ];
        };          
        specialArgs = {inherit username desktop pkgs-unstable inputs;};
      
      in
        nixpkgs.lib.nixosSystem {
          inherit specialArgs;
          system = "x86_64-linux";

          modules = [
            ./hosts/moon
            ./users/${username}/nixos.nix
            "${nixpkgs-unstable}/nixos/modules/services/networking/zapret2.nix"

            sops-nix.nixosModules.sops
            hermes-agent.nixosModules.default
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;

              home-manager.extraSpecialArgs = inputs // specialArgs;
              home-manager.users.${username} = import ./users/${username}/home.nix;
            }
          ];
        };
         
    };
  };
}
