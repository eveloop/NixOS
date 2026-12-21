{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Pinned to the stable ?ref=latest branch (v0.8.0) — tracking `main`
    # is upstream's own "unstable, might break installs" branch.
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      flake-parts,
      nixpkgs,
      ...
    }@inputs:
    let
      hosts = {
        AKATOSH.system = "x86_64-linux";
      };

      mkHost =
        hostName:
        { system }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            ./configuration.nix
            ./hosts/${hostName}
            inputs.sops-nix.nixosModules.sops
            inputs.nix-flatpak.nixosModules.nix-flatpak
            inputs.home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "hm-bak";
                sharedModules = [
                  inputs.sops-nix.homeManagerModules.sops
                  inputs.nix-flatpak.homeManagerModules.nix-flatpak
                ];
              };
            }
          ];
        };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = nixpkgs.lib.unique (nixpkgs.lib.catAttrs "system" (nixpkgs.lib.attrValues hosts));

      imports = [
        inputs.git-hooks.flakeModule
        inputs.treefmt-nix.flakeModule
      ];

      flake.nixosConfigurations = nixpkgs.lib.mapAttrs mkHost hosts;

      perSystem =
        {
          config,
          pkgs,
          system,
          ...
        }:
        let
          hostChecks = nixpkgs.lib.mapAttrs' (
            hostName: _:
            nixpkgs.lib.nameValuePair "host-${hostName}"
              inputs.self.nixosConfigurations.${hostName}.config.system.build.toplevel
          ) (nixpkgs.lib.filterAttrs (_: host: host.system == system) hosts);
        in
        {
          checks = hostChecks // {
            # Every file in secrets/ must be sops-encrypted (no keys needed).
            sops-metadata = pkgs.runCommand "check-sops-secrets" { nativeBuildInputs = [ pkgs.sops ]; } ''
              set -eu
              status=0
              for f in ${inputs.self}/secrets/*; do
                sopsStatus=$(sops filestatus "$f") || status=1
                echo "$f: $sopsStatus"
                echo "$sopsStatus" | grep -q '"encrypted":true' || {
                  echo "ERROR: $f is not a sops-encrypted file"
                  status=1
                }
              done
              test "$status" -eq 0
              touch $out
            '';
          };

          formatter = config.treefmt.build.wrapper;

          treefmt.config = {
            projectRootFile = "flake.nix";
            programs.nixfmt.enable = true;
          };

          pre-commit.settings = {
            enabledPackages = [
              pkgs.nil
              pkgs.sops
              pkgs.age
              pkgs.ssh-to-age
              pkgs.statix
              pkgs.deadnix
              pkgs.typos
              config.treefmt.build.wrapper
            ];
            hooks = {
              treefmt.enable = true;
              statix = {
                enable = true;
                settings.ignore = [ "hosts/*/hardware-configuration.nix" ];
              };
              deadnix = {
                enable = true;
                excludes = [ ".*hardware-configuration\\.nix" ];
              };
              typos = {
                enable = true;
                excludes = [ "secrets/" ];
              };
            };
          };

          devShells.default = config.pre-commit.devShell;
        };
    };
}
