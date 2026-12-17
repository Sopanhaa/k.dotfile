# k.dotfile

A minimal configuration and documentation repository for a Kubuntu desktop environment.

> **Status:** Initial scaffolding. The environment details below are user-provided and require verification on the target system. No application configurations or automation scripts are included yet.

## Objectives

- Document the actual desktop, terminal, development, and hardware environment.
- Keep selected configuration files organized and easy to maintain.
- Provide clear installation, recovery, and customization notes.
- Support reproducible installations without exposing private data.

## System specifications

| Component | Details |
| --- | --- |
| Operating system | Kubuntu 26.04 LTS |
| Desktop | KDE Plasma 6 |
| Session | Wayland |
| Laptop | MSI Thin 15 B12UCX |
| CPU | Intel Core i5-12450H |
| GPU | NVIDIA GeForce RTX 2050 |
| Memory | 16 GB DDR4 |
| Storage | 512 GB SSD |

## Technology stack

| Area | Tools |
| --- | --- |
| Terminal | Ghostty, Fish, Fisher, Tide, tmux, Neovim, LazyGit |
| Version control | Git |
| Containers | Docker |

## Repository structure

```text
k.dotfile/
├── system/       # Operating system, hardware baseline, and package records
├── kde/          # Plasma display and Wayland documentation
├── terminal/     # Terminal application configurations
├── development/  # Git and Docker configurations
├── hardware/     # Hardware-specific documentation and configuration
├── docs/         # Installation, configuration, and troubleshooting guides
├── assets/       # Screenshots and diagrams
├── scripts/      # Documentation for future maintenance scripts
├── README.md
├── LICENSE
└── .gitignore
```

## Screenshots

No screenshots have been added. Future screenshots will be stored in `assets/screenshots/` and shown here only after they are captured.

## Installation and guides

- [Installation guide](docs/installation.md)
- [Configuration guide](docs/configuration-guide.md)
- [Troubleshooting guide](docs/troubleshooting.md)
- [System documentation](system/README.md)

The installation procedure and package inventory are not yet verified. Follow the verification notes before using this repository for system recovery.

## Inspiration

The clean organizational style is inspired by [nmdra/Dotfiles](https://github.com/nmdra/Dotfiles). This repository uses its own structure and documentation.

## License

Released under the [MIT License](LICENSE).
