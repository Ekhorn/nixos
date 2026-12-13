{
  description = "My NixOS config";
  inputs = {
    stable.url = "github:NixOS/nixpkgs/nixos-26.11";
    unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "stable";

    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "stable";

    rust-overlay.url = "github:oxalica/rust-overlay";
    rust-overlay.inputs.nixpkgs.follows = "unstable";

    microvm.url = "github:microvm-nix/microvm.nix";
    microvm.inputs.nixpkgs.follows = "stable";

    nixos-anywhere-src.url = "github:nix-community/nixos-anywhere/1.14.0";
    nixos-anywhere-src.flake = false;

    nixos-hardware.url = "github:NixOS/nixos-hardware/72674a6b5599e844c045ae7449ba91f803d44ebc";
  };

  outputs =
    {
      self,
      stable,
      unstable,
      home-manager,
      disko,
      microvm,
      ...
    }@inputs:
    let
      inherit (self) outputs;

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      forAllSystems = f: stable.lib.genAttrs systems (system: f system stable.legacyPackages.${system});

      mkAnywhere =
        configuration: device:
        stable.lib.nixosSystem {
          modules = [
            configuration
            {
              disko.devices.disk.main.device = if device != null then device else "/dev/vda";
            }
          ];
          specialArgs = { inherit inputs outputs; };
        };
      mkNixos =
        configuration: overlays:
        stable.lib.nixosSystem {
          modules = [
            configuration
            {
              nixpkgs.overlays = import overlays { inherit inputs; };
              # Let 'nixos-version --json' know about the Git revision of this flake.
              # Ref https://www.tweag.io/blog/2020-07-31-nixos-flakes/#hermetic-evaluation
              system.configurationRevision = stable.lib.mkIf (self ? rev) self.rev;
            }
          ];
          specialArgs = {
            util = import ./lib/util.nix { inherit (stable) lib; };
            inherit inputs outputs;
          };
        };
      mkPi =
        configuration: overlays:
        mkNixos {
          imports = [
            configuration
            inputs.nixos-hardware.nixosModules.raspberry-pi-4
          ];
        } overlays;
      mkShell = file: pkgs: import file { inherit pkgs; };

      mkVmRunner = import ./lib/vm-runner.nix { inherit (stable) lib; };
    in
    {
      apps = forAllSystems (
        system: _:
        stable.lib.optionalAttrs ((stable.lib.systems.elaborate system).isLinux) {
          dev-vm = {
            type = "app";
            program = "${self.packages.${system}.dev-vm}/bin/dev-vm";
          };
        }
      );

      formatter = forAllSystems (system: pkgs: pkgs.nixfmt-rs);

      devShells = forAllSystems (
        system: pkgs: {
          default = mkShell ./shells/default.nix pkgs;
          playwright = mkShell ./shells/playwright.nix pkgs;
          openremote = mkShell ./shells/openremote.nix pkgs;
        }
      );

      homeManagerModules = import ./modules/home-manager;

      nixosConfigurations = {
        emu = mkNixos ./hosts/emu/configuration.nix ./overlays;
        laptop-koen = mkNixos ./hosts/laptop-koen/configuration.nix ./overlays;
        pc-koen = mkNixos ./hosts/pc-koen/configuration.nix ./overlays;
        toshiba = mkNixos ./hosts/toshiba/configuration.nix ./overlays;
        tuxtop = mkAnywhere ./hosts/tuxtop/configuration.nix "/dev/nvme0n1";
        pi = mkPi ./hosts/pi/configuration.nix ./overlays;
        main = mkAnywhere ./hosts/anywhere/main/configuration.nix "/dev/sda";
        spaced = mkAnywhere ./hosts/anywhere/spaced/configuration.nix "/dev/sda";
        anywhere = mkAnywhere ./hosts/anywhere/template/configuration.nix "/dev/sda";
      };

      nixosModules = import ./modules/nixos;

      packages = forAllSystems (
        system: pkgs:
        stable.lib.optionalAttrs ((stable.lib.systems.elaborate system).isLinux) (
          builtins.mapAttrs (host: mkVmRunner system pkgs) self.nixosConfigurations
          // {
            dev-vm = import ./packages/dev-vm.nix {
              inherit pkgs system microvm;
              nixosSystem = stable.lib.nixosSystem;
            };
            # Passthrough so `nixos-anywhere` works with the locked input.
            nixos-anywhere = pkgs.callPackage "${inputs.nixos-anywhere-src}/src" { };
          }
        )
      );

      debug = {
        # Source inspection, without evaluating a system configuration.
        sources = {
          stable = inputs.stable.outPath;
          unstable = inputs.unstable.outPath;
          home-manager = inputs.home-manager.outPath;
        };
      };
    };
}
