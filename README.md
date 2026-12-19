# NixOS Configuration

To install a host from this NixOS configuration on any Linux system see the instructions below.

To try out a host first see [VMs](#vms).

## Requirements

All instructions assume commands are run inside the repo directory with [Nix installed](https://nixos.org/download/). To run a specific revision without cloning:

```sh
nix run github:Ekhorn/nixos/<rev>#<...>
```

## Installation

The recommended path is to install from a second system over SSH using this flake's pinned `nixos-anywhere` package. The following should suffice if the target system is booted from NixOS e.g. the NixOS installer. If not, include the `kexec` phase (skip reboot until the user password is set).

```sh
nix run .#nixos-anywhere -- \
  --flake .#<host> \
  --target-host root@<ip address> \
  --phases disko,install \
  --generate-hardware-config nixos-generate-config ./hosts/<host>/hardware.nix
```

For disko-managed hosts, declare the layout and mounts in disko. `--phases disko,install` is destructive by default. Hosts without disko should follow the manual installation and formatting instructions below. `hardware.nix` and `fileSystems` do not create partitions or make missing devices valid.

Generating the hardware config is only needed on initial installation. To regenerate it run the following on the installed host:

```sh
sudo nixos-generate-config --no-filesystems --show-hardware-config > hosts/<host>/hardware-configuration.nix
```

Without a second system, boot the target from the NixOS installer USB:

```sh
nix build .#nixosConfigurations.<host>.config.system.build.diskoScript
sudo ./result                               # partitions + LUKS format
sudo nixos-install --flake .#<host>         # installs to /mnt, installs bootloader
```

Set the user password inside the mounted installation and reboot:

```sh
nixos-enter -c 'passwd <user>'
reboot
```

<details>
<summary>Manual installation steps</summary>

Based on <https://nixos.org/manual/nixos/stable/#sec-installation-manual>

```sh
sudo -i
```

<details>
<summary>Configure Wi-Fi</summary>

```sh
sudo systemctl start wpa_supplicant
```

```sh
wpa_cli
0
set_network 0 ssid "network"
OK
set_network 0 psk "password"
OK
enable_network 0
OK
quit
```

</details>

**UEFI (GPT)**

```sh
parted /dev/disk1 -- mklabel gpt
parted /dev/disk1 -- mkpart root ext4 512MB -8GB
parted /dev/disk1 -- mkpart ESP fat32 1MB 512MB
parted /dev/disk1 -- set 2 esp on
```

**(Optional) LUKS Setup**

```sh
cryptsetup luksFormat /dev/disk1part1
cryptsetup luksOpen /dev/disk1part1 crypted
mkfs.ext4 /dev/mapper/crypted
```

**Formatting**

```sh
mkfs.ext4 -L nixos /dev/disk1part1 # Skip when using LUKS
mkfs.fat -F 32 -n boot /dev/disk1part2
```

**Installing**

```sh
mount /dev/disk/by-label/nixos /mnt # No LUKS
mount /dev/mapper/crypted /mnt # LUKS
mkdir -p /mnt/boot
mount -o umask=077 /dev/disk/by-label/boot /mnt/boot
```

```sh
nixos-generate-config --root /mnt
```

Configure `hostname`, enable `networking.networkmanager.enable`, set `user` with package `git` and save.

```sh
nano /mnt/etc/nixos/configuration.nix
```

Install NixOS

```sh
nixos-install
```

Set user password and reboot.

```sh
nixos-enter --root /mnt -c 'passwd user'
reboot
```

</details>

<details>
<summary>Post-install Secrets Configuration</summary>

Update password manager.

```sh
keepassxc ~/Desktop/$USER.kdbx
```

Create and add a new SSH key.

```sh
ssh-keygen
cat ~/.ssh/id_*.pub >> modules/nixos/authorized_keys
git commit -m "conf: add authorized public key" --no-gpg-sign
```

Or when reusing a key.

```sh
ssh-add .ssh/id_*
nix shell nixpkgs#libsecret
secret-tool store --label="Unlock password for id_*" unique ssh-store:$HOME/.ssh/id_*
```

Then copy GPG from the other system. You may need to reboot the system.

```sh
ssh other@hostname 'gpg --export-secret-keys -a "$(gpg -K | rg -o "[A-F0-9]{40}")"' | gpg --import
gpg --edit-key "$(gpg -K | rg -o "[A-F0-9]{40}")"
seahorse
```

</details>

<details>
<summary>Mounting drives</summary>

<!-- TODO: declare these in the host's disko config once the disk.destroy safety model lands -->

List drives

```sh
lsblk -f -o NAME,UUID,FSTYPE,SIZE
```

Set drive to mount

```sh
hx hosts/<host>/hardware-configuration.nix
```

```nix
fileSystems."/mnt/hdd" =
  { device = "/dev/disk/by-uuid/uuid";
    fsType = "ext4";
  };
```

</details>

<details>
<summary>Troubleshooting</summary>

**Reformatting drive while still in hardware-config**

```sh
cat /etc/fstab # Expected paths
tune2fs -U <UUID> /dev/sdX
reboot
```

</details>

### Rebuilding a remote host

```sh
nixos-rebuild --target-host host --sudo --ask-sudo-password switch --flake .#host
```

If remote builds aren't working you can always copy the config to the remote
and build on the remote (potentially at the cost of a slower build).

### VMs

You can build and virtualize any host using:

```sh
nix run .#<host>
```

<details>
<summary>Manual disk resize</summary>

**Host**

```sh
sudo qemu-img resize /path/to/qemu/<vm-name>.qcow2 +10G
```

**Guest**

```sh
lsblk
sudo parted /dev/vda
> print
> resizepart 1 10GB
> quit
sudo resize2fs /dev/vda1
df -h
```

</details>
