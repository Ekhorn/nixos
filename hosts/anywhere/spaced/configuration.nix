{
  config,
  inputs,
  lib,
  modulesPath,
  outputs,
  pkgs,
  ...
}:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    (modulesPath + "/profiles/qemu-guest.nix")
    ./hardware.nix
    inputs.disko.nixosModules.disko
    inputs.home-manager.nixosModules.home-manager
  ]
  ++ (builtins.attrValues (import ../../../modules/nixos/anywhere));

  environment.systemPackages = map lib.lowPrio [ ];

  home-manager = {
    backupFileExtension = "backup";
    extraSpecialArgs = { inherit outputs; };
    useGlobalPkgs = true;
    useUserPackages = true;
    users.${config.user.username} = import ./home.nix;
  };

  networking.hostName = "spaced";

  system.stateVersion = "24.11";

  user.enable = true;
  user.username = "spaced";
  user.extraGroups = [
    "wheel"
    "docker"
  ];
  user.extraKeys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOpnh3ftRObnt6vht3N6qcJbpzHzzXi/5eE0gr7aT5G4"
  ];
  user.shell = pkgs.zsh;

  virtualisation.docker.enable = true;
}
