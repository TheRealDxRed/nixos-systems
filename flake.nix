{
  description = "Modular NixOS system configurations - Red's machines";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprland = {
      url = "github:hyprwm/Hyprland";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake/beta";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    home-manager-users = {
      url = "github:TheRealDxRed/home-manager-users";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.hyprland.follows = "hyprland";
      inputs.stylix.follows = "stylix";
      inputs.zen-browser.follows = "zen-browser";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      stylix,
      ...
    }@inputs:
    let
      lib = inputs.nixpkgs.lib;
      userOverrides = pkgs: import ./users.nix { inherit inputs pkgs lib; };

      baseUserOpts = pkgs: {
        isNormalUser = true;
        extraGroups = [ "networkmanager" ];
        shell = pkgs.fish;
      };

      mkUserOpts = name: pkgs: (baseUserOpts pkgs) // ((userOverrides pkgs).${name} or { });

      mkHostConfig =
        {
          system,
          extraModules,
          staticUsers,
          dynamicUsers,
        }:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
            config.allowUnfreePredicate = _: true;
          };
        in
        inputs.nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs; };
          modules = [
            ./base.nix
            { nixpkgs.pkgs = pkgs; }
            home-manager.nixosModules.home-manager
            (
              {
                config,
                lib,
                pkgs,
                ...
              }:
              {
                # provision OS accounts for all provided users
                users.users = builtins.listToAttrs (
                  builtins.map (name: {
                    inherit name;
                    value = (mkUserOpts name pkgs);
                  }) (staticUsers ++ dynamicUsers)
                );
                users.groups.admin = { };
                users.groups.static.members = staticUsers;
                users.groups.dynamic.members = dynamicUsers;
                users.mutableUsers = false;

                # enable home-manager static user configs
                home-manager.useGlobalPkgs = true;
                home-manager.useUserPackages = true;
                home-manager.users = lib.genAttrs staticUsers (
                  name: inputs.home-manager-users.homeModules.${system}.${name}
                );
                home-manager.extraSpecialArgs = {
                  inherit system;
                  inputs = inputs.home-manager-users.inputs // inputs;
                };

                # provide home-manager package for dynamic users
                environment.systemPackages = [ pkgs.home-manager ];
              }
            )
          ]
          ++ extraModules;
        };
    in
    {
      nixosConfigurations = {
        "redpanda" = mkHostConfig {
          system = "x86_64-linux";
          extraModules = [
            stylix.nixosModules.stylix

            ./hosts/redpanda.nix
            ./modules/laptop.nix
            # ./modules/virtualisation-host.nix
            ./modules/login/regreet.nix
            ./modules/desktop/appimage.nix
            ./modules/desktop/hyprland.nix
            ./modules/desktop/stylix.nix
          ];
          staticUsers = [
            "root"
            "admin"
          ];
          dynamicUsers = [
            "dev"
            "gaming"
            "school"
          ];
        };
      };
    };
}
