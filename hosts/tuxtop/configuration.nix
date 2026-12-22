{
  inputs,
  modulesPath,
  pkgs,
  ...
}:

{
  imports = [
    ./disko-config.nix
    ./hardware.nix
    inputs.disko.nixosModules.disko
    (modulesPath + "/profiles/qemu-guest.nix")
    ../../modules/nixos/ssh.nix
    ../../modules/nixos/user.nix
    ../../modules/nixos/build-vm.nix
    ../../modules/nixos/remote/default.nix
  ];

  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.enable = true;
  boot.resumeDevice = "/dev/mapper/crypted";

  environment.systemPackages = with pkgs; [
    git # fetch this flake for updates
  ];

  networking.hostName = "tuxtop";
  networking.networkmanager.enable = true;
  programs.zsh.enable = true;

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 64 * 1024; # 64GB
    }
  ];

  system.stateVersion = "26.11";

  time.timeZone = "Europe/Amsterdam";

  user.enable = true;
  user.username = "koen";
}
