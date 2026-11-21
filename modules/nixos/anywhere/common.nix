{ config, ... }:

{
  boot.loader.grub = {
    configurationLimit = 10;
    # no need to set devices, disko will add all devices that have a EF02 partition to the list already
    # devices = [ ];
    efiSupport = true;
    efiInstallAsRemovable = true;
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [
      "root"
      "@wheel"
    ];
  };

  security.sudo.wheelNeedsPassword = true;
  security.pam.sshAgentAuth.enable = true;

  programs.zsh.enable = true;

  users.users = {
    root.openssh.authorizedKeys.keys =
      config.users.users."${config.user.username}".openssh.authorizedKeys.keys;
  };
}
