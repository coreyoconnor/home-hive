# Project Overview

This repository, "home-hive," is a comprehensive NixOS configuration for managing a network of computers (a "hive"). It utilizes Nix Flakes to ensure reproducible builds and deployments. The configurations are highly modular, with clear separation for different machines, hardware, services, and network settings.

A key component of this setup is the use of the [nix_configs](https://github.com/coreyoconnor/nix_configs) flake, which acts as a library to provide abstractions that simplify the creation of each computer's configuration.

The project is structured to manage several distinct machines, including servers, desktops, and Raspberry Pi devices. It leverages NixOS modules to create reusable and composable configurations, making it easy to maintain and extend the system.

### Flashing Raspberry Pi Images

After building, the images can be flashed to an SD card.

1.  Decompress the image: `unzstd <image-file>`
2.  Use `rpiboot` to prepare the Raspberry Pi.
3.  Flash the image using `dd`: `sudo dd if=<decompressed-image> of=/dev/sdX bs=4M conv=fsync`

### Development Environment

The development environment is managed by Nix. You can enter a development shell by running:

```bash
nix develop
```

This will provide a shell with the tools specified in `devshell.toml`, such as `minicom` and `rpiboot`.

## Development Conventions

### Directory Structure

The repository is organized into the following key directories:

*   `computers/`: Contains the main configuration for each individual machine in the hive.
*   `modules/`: Provides reusable NixOS modules for configuring various aspects of the system, such as desktop environments, services, and hardware.
*   `hardware/`: Defines hardware-specific configurations for different CPU architectures and devices.
*   `defaults/`: Contains the base NixOS configuration that is shared across all machines.
*   `network/`: Manages the network configuration for the hive.
*   `installer/`: Defines the configuration for a custom NixOS installer.
*   `bin/`: Contains helper scripts for building and managing the system.

### Adding a New Machine

To add a new machine to the hive:

1.  Create a new directory in `computers/` for the machine.
2.  Create a `default.nix` file in the new directory, importing the necessary modules and defining the machine-specific configuration.
3.  Add the new machine to the `systems` map passed to `nix_configs.lib.mkFlake` in `flake.nix`. The library generates `nixosConfigurations` and deploy-rs nodes.

### Deployment and Validation

Deployments use deploy-rs through `nix_configs`. Each system profile activates as `root`; the SSH user is separate and defaults to the local username unless overridden.

For UFO, use a non-root SSH account with a working key and sudo password:

```bash
deploy .#ufo --ssh-user coconnor --interactive-sudo true
# Equivalent wrapper usage:
prod-apply ufo --ssh-user coconnor --interactive-sudo true
```

`dev-apply` uses development flake inputs; `prod-apply` uses the pinned inputs. The current wrappers pass `--skip-checks` and `--auto-rollback false`; do not assume they provide activation-failure rollback. Magic rollback is separate and enabled by deploy-rs by default. Verify wrapper behavior when updating `nix_configs`.

Before changing authentication, verify non-root key access and a working account password, and keep a recovery session or console available. `sudo -k; sudo -v` does not verify the password while the running policy still permits passwordless sudo. Do not deploy or reboot without explicit user approval.

Evaluate affected options and run `git diff --check` after changes. For example:

```bash
nix eval --offline --no-update-lock-file --json .#nixosConfigurations.ufo.config.services.openssh.settings
nix eval --offline --no-update-lock-file --json .#nixosConfigurations.ufo.config.networking.firewall.allowedTCPPorts
```

Evaluation is not a build or proof of the deployed state. Report separately what was evaluated, built, and deployed. Preserve unrelated staged and unstaged edits.

### Security and Network Constraints

See ../SECURITY-NOTES.md

### Custom Modules

Custom NixOS modules are located in the `modules/` directory. These modules can be imported into machine configurations to provide specific functionality. When creating a new module, follow the standard NixOS module conventions, defining options and configuration settings.
