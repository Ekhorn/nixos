{
  inputs,
  lib,
  modulesPath,
  pkgs,
  ...
}:

{
  imports = [
    (modulesPath + "/profiles/qemu-guest.nix")
    ./hardware.nix
    inputs.disko.nixosModules.disko
  ]
  ++ (builtins.attrValues (import ../../modules/nixos/anywhere));

  disko.devices.disk.main.device = "/dev/sda";

  environment.systemPackages = map lib.lowPrio [ ];

  networking.hostName = "anywhere";

  services.openssh = {
    enable = true;
    ports = [ 22 ];
    settings = {
      # PasswordAuthentication = false;
      # PermitRootLogin = "no";
      # UsePAM = false;
      # KbdInteractiveAuthentication = false;
    };
  };

  system.stateVersion = "26.05";

  user.enable = true;
  user.username = "koen";
  user.extraGroups = [
    "wheel"
    "docker"
  ];
  user.shell = pkgs.bash;
}
