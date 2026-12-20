# nixos-config

**Last edited:** 20-12-2026 | **Last update commit:** `f2d01a1`

Declarative, flake-driven NixOS configuration with a **"Fork & Adapt"** architecture. One flake builds every target (`nogui`, GNOME, KDE Plasma 6, COSMIC) via a Cartesian matrix—daily-driven on a Dell Latitude 3530 with a reusable template for other machines.

- **Channel:** `nixos-26.11` + `home-manager` `release-26.11` (`nixpkgs`, `nixos-hardware`, `disko`, `nix-flatpak`)
- **Kernel:** Latest mainline (`linuxPackages_latest`) by default, `linux-lts` boot specialisation fallback, `tmpfs` `/tmp`
- **Boot & Security:** Limine + Secure Boot (`sbctl` auto keygen/enrollment), `run0` (with `sudo` shim & persistent auth)
- **Storage & Maintenance:** Disko GPT → LUKS → Btrfs (`@root`, `@home`, `@nix`), optional TPM2 unlock, `zram` swap, weekly `fstrim` & Btrfs scrub, `nh`

---

## Architecture & Agent Conventions

> [!IMPORTANT]
> Maintain strict layer separation when modifying this repository:

- **`hw/device/<name>/`**: Hardware definitions (`hardware-configuration.nix`), hostname, GPU imports (`../../gpu/<vendor>`), kernel tweaks, and `disko.devices.disk.main.device`. Never import DEs, users, or apps here.
- **`desktop/`**: Hardware-agnostic GUI baseline (`base-desktop.nix`), DEs (`gnome`, `kde`, `cosmic`), and input methods (`lang-extra/`). Never add hardware-specific assumptions.
- **`apps/`**: System apps, Flatpak/AppImage, Podman/Distrobox/VMware, Wine, firewall rules, and overlays/workarounds (`app-fixes.nix`).
- **`system/`**: Host-, desktop-, and user-agnostic OS baseline (Limine, kernel, `run0`, fonts, zram, TPM2, Disko layout). Never hardcode target block devices in [`system/disko.nix`](system/disko.nix).
- **`users/`**: Immutable declarative accounts (`users.mutableUsers = false`, `services.userborn.enable = true`) and Home Manager profiles in `users/<name>/default.nix`.
- **`misc/`**: System-wide fixes and kernel parameter tweaks imported by `baseModule`.
- **Conventions**: Use `lib.mkDefault` for overridable baseline defaults; place package overlays/workarounds in [`apps/app-fixes.nix`](apps/app-fixes.nix); never hardcode standalone `nixosConfigurations` in [`flake.nix`](flake.nix) (register hosts in `hwModule`/`hostModule` for `lib.mapCartesianProduct`); always preserve `specialArgs = { inherit inputs; };`.

---

## Repository Layout

```text
.
├── flake.nix                  # Inputs & host × desktop Cartesian matrix
├── cp-hwconf.sh               # Helper to copy hardware-configuration.nix
├── FONTS.md                   # Font & i18n rendering notes
├── apps/
│   ├── apps.nix               # Curated apps, Wine, Podman/Distrobox/VMware, Flatpak, AppImage, WARP, LocalSend, firewall
│   └── app-fixes.nix          # Overlays (Kdenlive GNOME wrapper, VMware kmodigest fix)
├── desktop/
│   ├── base-desktop.nix       # PipeWire (+ pipewire.jack), Bluetooth, printing, Plymouth, input-remapper
│   ├── gnome-desktop.nix      # GNOME 51, extensions, adw-gtk3, Resources, Refine, File Roller
│   ├── kde-desktop.nix        # KDE Plasma 6, plasma-login-manager, fcitx5, ksshaskpass
│   ├── cosmic-desktop.nix     # COSMIC desktop & greeter
│   └── lang-extra/            # Extra IMEs & fonts (Bangla / OpenBangla)
├── hw/
│   ├── device/
│   │   ├── generic/           # Template for new machines (do not overwrite)
│   │   └── dell-l3530/        # Dell Latitude 3530 (daily driver)
│   ├── extra/chipsailing-cs9711/ # Patched libfprint for CS9711 (not currently attached)
│   └── gpu/
│       ├── intel/             # Intel VA-API & compute runtime
│       └── nvidia/            # EXPERIMENTAL PoC: untested placeholders only
├── misc/
│   ├── fixes/                 # disk-writeback-fix, rem-drive-sync-fix (udisks2/udev), usr-fix (bindfs /usr/share)
│   └── tweaks/                # karg-tweaks (mitigations, i915/iwlwifi power tuning)
├── system/                    # base.nix, disko.nix, tpm2.nix, zram.nix
└── users/                     # default.nix (userborn/immutable), faeizmahrus/, guest/
```

> [!NOTE]
> **`hw/gpu/nvidia/` is an untested PoC.** The files there exist strictly as experimental placeholders and have not been verified on actual NVIDIA hardware.

---

## Flake Targets (`<host>-<variant>`)

[`flake.nix`](flake.nix) combines `baseModule` (`system/`, `users/`, `misc/`, `home-manager`) + `desktopModule.<variant>` + `hostModule.<host>` via `lib.mapCartesianProduct`.

| Axis         | Values                                                                      |
| ------------ | --------------------------------------------------------------------------- |
| **Hosts**    | `dell-l3530`, `generic` (plus any host added to `hostModule`)               |
| **Variants** | `desktop` (alias for `gnome`), `gnome`, `kde`, `cosmic`, `nogui` (headless) |

Examples: `dell-l3530-desktop`, `dell-l3530-kde`, `dell-l3530-cosmic`, `dell-l3530-nogui`, `generic-nogui`.

> **Ad-hoc apps:** Keep [`apps/apps.nix`](apps/apps.nix) minimal. Add personal/extra apps via Home Manager (`users/<name>/default.nix`), Flatpak, Distrobox, or `nix profile add nixpkgs#<pkg>` (pass `--impure` with `{ allowUnfree = true; }` in `~/.config/nixpkgs/config.nix` for unfree packages).

---

## Fork & Adapt

### 1. Users

[`users/default.nix`](users/default.nix) sets `users.mutableUsers = false` and `services.userborn.enable = true`; accounts and password hashes are strictly declarative.

1. Generate a password hash:
   ```sh
   nix shell nixpkgs#mkpasswd -c mkpasswd -m yescrypt
   ```
2. Create `users/<name>/default.nix`:
   ```nix
   { pkgs, ... }: {
     users.users.alice = {
       isNormalUser = true;
       extraGroups = [ "wheel" "networkmanager" ];
       shell = pkgs.fish;
       initialHashedPassword = "$y$...";
     };
     home-manager.users.alice = {
       home.stateVersion = "26.11";
       home.packages = [ pkgs.jq ];
     };
   }
   ```
3. Add `./alice` (Optionally, remove `./faeizmahrus` if you are forking the repo for personal use) in [`users/default.nix`](users/default.nix).

### 2. New Device

[`hw/device/generic/`](hw/device/generic) is a reference template—copy it for each machine:

1. Copy template & generate hardware config (without filesystems, since Disko manages them):
   ```sh
   cp -r hw/device/generic hw/device/<name>
   sudo nixos-generate-config --no-filesystems --show-hardware-config > hw/device/<name>/hardware-configuration.nix
   ```
2. Edit `hw/device/<name>/default.nix` with hostname, target disk (`lsblk` or `/dev/disk/by-id/...`), and GPU module if needed:
   ```nix
   { ... }: {
     networking.hostName = "<name>-nixos";
     disko.devices.disk.main.device = "/dev/nvme0n1";
     imports = [
       ./hardware-configuration.nix
       # ../../gpu/intel
     ];
   }
   ```
3. Register `<name>` under `hwModule` and `hostModule` in [`flake.nix`](flake.nix). If your machine has a profile in [`nixos-hardware`](https://github.com/NixOS/nixos-hardware), include it alongside `./hw/device/<name>` (see `dell-l3530` for an example):
   ```nix
   hwModule = {
     <name> = [
       # Optional: attach a matching nixos-hardware module if available
       inputs.nixos-hardware.nixosModules.<vendor-model>
       ./hw/device/<name>
     ];
   };

   hostModule = {
     <name> = hwModule.<name>;
   };
   ```
   All desktop & `nogui` variants are generated automatically.

---

## Installation

> [!CAUTION]
> Disko **irreversibly erases** the target disk. Verify device paths before running.

1. Boot a NixOS LiveISO and clone the repo:
   ```sh
   git clone https://gitlab.com/ScatteredCognition/nixos-config.git && cd nixos-config
   ```
2. Prepare your device folder and target disk (see **New Device** above), or override the disk on the CLI with `--disk main /dev/<disk>`.
3. Partition, format, and mount with Disko:
   ```sh
   sudo nix --experimental-features "nix-command flakes" run github:nix-community/disko/latest -- \
     --mode destroy,format,mount --flake .#<host>-desktop
   ```
4. Generate hardware config, install, and reboot:
   ```sh
   sudo nixos-generate-config --root /mnt --no-filesystems --show-hardware-config > hw/device/<host>/hardware-configuration.nix
   sudo nixos-install --flake .#<host>-desktop --no-root-password
   reboot
   ```

---

## Secure Boot & TPM2

### Secure Boot (Limine + `sbctl`)

[`system/base.nix`](system/base.nix) enables Limine Secure Boot with `autoGenerateKeys` and `autoEnrollKeys` (including Microsoft and firmware-builtin certs).

1. Enter UEFI settings and put Secure Boot into **Setup Mode** (clear/erase Secure Boot keys).
2. Boot NixOS and switch: `sudo nixos-rebuild switch --flake .#<host>-desktop` (generates keys in `/var/lib/sbctl`, signs bootloader, enrolls keys into NVRAM).
3. Re-enable Secure Boot in UEFI if it did not re-arm automatically, then verify with `sudo sbctl status`.

### TPM2 LUKS Auto-Unlock

Seal LUKS to TPM2 PCRs 5 and 7 (firmware & Secure Boot state):

```sh
sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=5+7 /dev/nvme0n1p2
```

> If Secure Boot keys are ever regenerated/re-enrolled, wipe (`--wipe-slot=tpm2`) and re-enroll.

---

## Maintenance & Upgrades

### Routine Updates & Deployment

- **Update flake inputs (`flake.lock`)**:

  ```sh
  nix flake update
  ```

  Refreshes all pinned inputs (`nixpkgs`, `home-manager`, `nixos-hardware`, `disko`, `nix-flatpak`) in `flake.lock` to the latest commits on their configured branches. To update a single input only, run `nix flake update <input>` (e.g., `nix flake update nixpkgs`).

- **Test-build without modifying the system**:

  ```sh
  nixos-rebuild build --flake path:.#<host>-desktop
  ```

  Evaluates and builds the target configuration into `./result` without touching the live system or bootloader. Using `path:.#` includes uncommitted and untracked local edits.

- **Deploy for next boot (recommended)**:
  ```sh
  nixos-rebuild boot --sudo --flake .#<host>-desktop
  ```
  Builds the configuration as your regular user, then elevates only for profile activation and Limine bootloader installation via `--sudo` (handled by `run0`'s `sudo` shim). Unlike `switch`, `boot` queues the new generation as the default entry for your next reboot without restarting live services, desktop sessions, or swapping kernels underneath a running system.
  - Use `--flake path:.#<host>-desktop` if you have uncommitted changes in the repo.
  - Use `nixos-rebuild switch --sudo --flake .#<host>-desktop` only when you want to activate changes immediately without rebooting.

### Upgrading to a New NixOS Release

1. **Update release channel URLs in [`flake.nix`](flake.nix)**:
   - Update `inputs.nixpkgs.url` to the target channel (e.g., `"https://channels.nixos.org/nixos-YY.MM/nixexprs.tar.zst"`).
   - Update `inputs.home-manager.url` to the matching release branch (e.g., `"github:nix-community/home-manager/release-YY.MM"`).
   - Rolling inputs (`nixos-hardware`, `disko`, `nix-flatpak`) track their default branches and usually do not need URL edits.
2. **Refresh the lockfile**:
   ```sh
   nix flake update
   ```
3. **Evaluate and test-build before deploying**:
   ```sh
   nix flake check path:.
   nixos-rebuild build --flake path:.#<host>-desktop
   ```
   Inspect any evaluation warnings, removed/renamed options, or overlay failures (such as workarounds in [`apps/app-fixes.nix`](apps/app-fixes.nix) or desktop modules) and resolve them before activating.
4. **Install as the next boot entry and reboot**:
   ```sh
   nixos-rebuild boot --sudo --flake path:.#<host>-desktop
   reboot
   ```
   Prefer `boot` over `switch` for release upgrades so the new kernel, `systemd`, and desktop stack start cleanly. If anything fails to boot, select the previous generation from the Limine menu to roll back.
5. **Verify and commit**:
   Confirm services, desktop session, and Secure Boot/TPM2 behave normally, then commit the updated `flake.nix`, `flake.lock`, and any compatibility fixes.
6. **Do not bump state versions**:
   Keep `system.stateVersion` in [`system/base.nix`](system/base.nix) and `home.stateVersion` in `users/<name>/default.nix` pinned to the original installation release unless you are intentionally migrating stateful application/system data.
