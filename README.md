# Nixify

A modular NixOS configuration using the **aspects pattern** for composable system configuration.

## Structure

```
.
├── flake.nix              # Flake entry point
├── hosts/                 # Host-specific configurations
│   ├── <hostname>/
│   │   ├── host.nix       # Host config and aspect overrides
│   │   ├── fs.nix         # Filesystem layout
│   │   ├── hardware.nix   # Hardware configuration
│   │   └── user/          # User and home setup (hjem)
│   └── default.nix        # Host definitions and aspect lists
├── modules/
│   ├── aspects/           # Reusable configuration modules
│   └── options/           # Custom option definitions
└── parts/                 # Flake parts (lib, packages, modules)
```

## Aspects

Aspects are self-contained, composable configuration modules. Each aspect configures a specific feature of the system.

### Available Aspects

| Category | Aspects |
|----------|---------|
| boot-loader | `grub`, `grub/efi`, `systemd-boot` |
| console | `fonts`, `theme` |
| cpu | `intel` |
| desktopManager | `gnome`, `plasma`, `plasma/karousel` |
| displayManager | `gdm`, `sddm`, `plasma-login-manager`, `greetd/tuigreet-niri` |
| gpu | `intel`, `intel-nvidia`, `nvidia`, `virtio` |
| input | `mac-shortcuts` |
| kernel | `latest`, `zen` |
| localization | default |
| nix | `settings` |
| nixpkgs | default |
| programs | `common`, `discord/*`, `firefox`, `ghostty`, `obs-studio`, `renderdoc`, `rmpc` |
| security | default, `firewall` |
| services | `bluetooth`, `dbus`, `mpd`, `openssh`, `pipewire`, `power`, `printing`, `pulseaudio` |
| shell | `fish` |
| system | `network` |
| virtualization | `distrobox`, `docker`, `libvirt_qemu`, `podman` |
| wayland | `niri`, `swaybg` |

## Usage

### Adding Aspects to a Host

In `hosts/default.nix`, add aspects to the host's aspect list:

```nix
seiren = mkNixosSystem {
  hostname = "seiren";
  username = "frenzfries";
  system = "x86_64-linux";
  modules = mkModulesFor "seiren" {
    aspects = [
      "boot-loader/grub"
      "boot-loader/grub/efi"
      "kernel/zen"
      "services/pipewire"
      "programs/firefox"
      # ... add more aspects
    ];
  };
};
```

### Creating a New Host

1. Create directory `hosts/<hostname>/`

2. Add required files:
   ```
   hosts/<hostname>/
   ├── host.nix      # Main config, imports, and overrides
   ├── fs.nix        # Filesystem mounts
   ├── hardware.nix  # Hardware-specific settings
   └── user/         # User configuration (optional)
   ```

3. Add host definition in `hosts/default.nix`:
   ```nix
   <hostname> = mkNixosSystem {
     hostname = "<hostname>";
     username = "<username>";
     system = "x86_64-linux";
     modules = mkModulesFor "<hostname>" {
       aspects = [
         # list your aspects here
       ];
     };
   };
   ```

### Creating a New Aspect

1. Create `modules/aspects/<category>/<name>/default.nix`:
   ```nix
   { pkgs, config, lib, ... }: {
     # Your configuration here
     environment.systemPackages = [ pkgs.example ];
   }
   ```

2. Use the aspect by adding `"<category>/<name>"` to a host's aspect list.

### Overriding Aspect Options

Override aspect defaults in your host's `host.nix`:

```nix
{
  imports = [ ./fs.nix ./hardware.nix ./user ];

  # Override aspect options
  nixify.aspect.programs.ghostty.font = "iosevka";
  system.modules.shell.fish.features.integrations = ["eza" "git"];

  # Standard NixOS options
  time.timeZone = "Asia/Kathmandu";
  system.stateVersion = "25.05";
}
```

## Building

```bash
# Switch to configuration
sudo nixos-rebuild switch --flake .#<hostname>

# Test configuration
sudo nixos-rebuild test --flake .#<hostname>
```

## NixOS VM on macOS (`maclaurin`)

Following [mitchellh/nixos-config](https://github.com/mitchellh/nixos-config): macOS stays the
host, and a Hyprland desktop (rose-pine, ghostty, fish) runs as a UTM guest that the repo
`Makefile` drives over ssh. UTM's QEMU backend, unlike Apple Virtualization, gives Linux guests
3D acceleration (virgl, translated to Metal), which Hyprland needs.

1. Install UTM with Homebrew (`brew install --cask utm`; it ships its own QEMU). Create a VM:
   *Virtualize* → *Linux*, **QEMU backend** (leave *Use Apple Virtualization* off), the NixOS
   **aarch64** ISO, 4+ cores, 8+ GB RAM, 100+ GB disk, *Shared Network*. Before first boot, in the
   VM's settings set *Display* → `virtio-gpu-gl-pci` (**GPU Supported**). Install NixOS by hand.
   `hosts/maclaurin/fs.nix` mounts by label: root `mkfs.ext4 -L NixOS`, EFI
   `mkfs.fat -F 32 -n Boot`. Swap is a 4 GiB swapfile, so no swap partition.
2. First switch, inside the VM (flakes aren't on yet in a fresh install):
   ```bash
   nix-shell -p git --run "git clone https://github.com/ArMonarch/Nixify.git ~/Nixify"
   cd ~/Nixify
   sudo nixos-rebuild boot --flake .#maclaurin --option experimental-features "nix-command flakes"
   sudo reboot
   ```
3. Day to day, push edits from the Mac (`ip a` in the VM for the address; user `frenzfries`,
   password `initial` until you change it):
   ```bash
   make vm/deploy NIXADDR=<ip>   # rsync this repo to /nixify in the VM and switch
   ```

## Dark / light mode

Apps under niri (Firefox, Chromium/Electron, GTK4, and Qt through
`QT_QPA_PLATFORMTHEME=xdgdesktopportal`) follow GNOME's `color-scheme`, read through the GTK
portal. `gsettings` isn't installed, so set it with `dconf`; it takes effect live.

```bash
# dark
dconf write /org/gnome/desktop/interface/color-scheme "'prefer-dark'"
dconf write /org/gnome/desktop/interface/gtk-theme "'Adwaita-dark'"   # older GTK3 apps

# light
dconf write /org/gnome/desktop/interface/color-scheme "'prefer-light'"
dconf write /org/gnome/desktop/interface/gtk-theme "'Adwaita'"

# current value
dconf read /org/gnome/desktop/interface/color-scheme
```

The equivalent with `gsettings` (`nix shell nixpkgs#glib`, needs `gsettings-desktop-schemas`):
`gsettings set org.gnome.desktop.interface color-scheme prefer-dark`.

The console, btop, fish, Ghostty and Hyprland follow the host's Nixify `colorScheme` instead: a host
imports a `colorScheme/<name>` aspect for the palette and turns on what to theme in its `host.nix`,
for example `nixify.colorScheme.targets.ghostty.enable = true;`. Every target is off until enabled.

## Dependencies

- [flake-parts](https://github.com/hercules-ci/flake-parts) - Modular flake framework
- [hjem](https://github.com/feel-co/hjem) - Home configuration (home-manager alternative)

## License
MIT
