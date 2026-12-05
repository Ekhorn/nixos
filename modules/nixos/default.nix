{
  # The following modules MUST be specific, and NOT general like "security" or
  # "services", only "common" is allowed.
  build-vm = import ./build-vm.nix;
  common = import ./common.nix;
  docker = import ./docker.nix;
  firefox = import ./firefox.nix;
  gnome = import ./gnome.nix;
  # greetd = import ./greetd.nix;
  # hyprland = import ./hyprland.nix;
  nix-ld = import ./nix-ld.nix;
  # nvidia = import ./nvidia.nix;
  qemu = import ./qemu.nix;
  # qmk = import ./qmk.nix;
  rust = import ./rust.nix;
  ssh = import ./ssh.nix;
  tailscale = import ./tailscale.nix;
  user = import ./user.nix;
  # wayland = import ./wayland.nix;
}
