<h1 align="center">k.dotfile</h1>

<p align="center">
  <i>My personal dotfiles and documentation for a Kubuntu + KDE Plasma 6 (Wayland) desktop.</i>
</p>

<p align="center">
  <a href="https://kubuntu.org"><img src="https://img.shields.io/badge/Kubuntu_26.04_LTS-0079C1?style=flat-square&logo=kubuntu&logoColor=white" alt="Kubuntu 26.04 LTS"></a>
  <a href="https://kde.org/plasma-desktop/"><img src="https://img.shields.io/badge/KDE_Plasma_6-1D99F3?style=flat-square&logo=kdeplasma&logoColor=white" alt="KDE Plasma 6"></a>
  <a href="https://wayland.freedesktop.org"><img src="https://img.shields.io/badge/Wayland-FFBC00?style=flat-square&logo=wayland&logoColor=black" alt="Wayland"></a>
  <a href="https://ghostty.org"><img src="https://img.shields.io/badge/Ghostty-3551F3?style=flat-square&logo=ghostty&logoColor=white" alt="Ghostty"></a>
  <a href="https://fishshell.com"><img src="https://img.shields.io/badge/Fish-34C534?style=flat-square&logo=fishshell&logoColor=white" alt="Fish"></a>
  <a href="https://neovim.io"><img src="https://img.shields.io/badge/Neovim-57A143?style=flat-square&logo=neovim&logoColor=white" alt="Neovim"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue?style=flat-square" alt="MIT License"></a>
</p>

---

## System

| Component | Details |
| :-- | :-- |
| **OS** | Kubuntu 26.04 LTS |
| **Desktop** | KDE Plasma 6 |
| **Session** | Wayland |
| **Device** | MSI Thin 15 B12UCX |
| **CPU** | Intel Core i5-12450H |
| **GPU** | NVIDIA GeForce RTX 2050 |

Full hardware details: [system/hardware.md](system/hardware.md)

## Applications

| Category | Application |
| :-- | :-- |
| **Terminal** | Ghostty |
| **Shell** | Fish · Tide · Fisher |
| **Editor** | Neovim |
| **Multiplexer** | tmux |
| **Git tools** | Git · LazyGit |
| **Containers** | Docker |

---

## Preview

<p align="center"><i>Screenshots coming soon.</i></p>

<!--
Add screenshots to assets/screenshots/, then uncomment and adjust the paths:

<p align="center">
  <img src="assets/screenshots/desktop.png" alt="Desktop" width="48%">
  <img src="assets/screenshots/terminal.png" alt="Terminal" width="48%">
</p>
<p align="center">
  <img src="assets/screenshots/desktop-full.png" alt="Full desktop" width="90%">
</p>
-->

---

## Repository Structure

```text
k.dotfile/
├── system/        # OS info, hardware baseline, and package records
├── kde/           # Plasma, display, and Wayland notes
├── terminal/      # Ghostty, Fish, Tide, tmux, Neovim, LazyGit configs
├── development/   # Git and Docker configuration
├── hardware/      # NVIDIA, graphics, audio, and power management
├── docs/          # Installation, configuration, troubleshooting, and roadmap
├── scripts/       # Maintenance script notes
├── assets/        # Screenshots and diagrams
├── README.md
├── LICENSE
└── .gitignore
```

---

## Documentation

- [Installation guide](docs/installation.md)
- [Configuration guide](docs/configuration-guide.md)
- [Troubleshooting guide](docs/troubleshooting.md)
- [Terminal and shell roadmap](docs/roadmap.md)
- [System documentation](system/README.md)

---

## License

Released under the [MIT License](LICENSE).

<p align="center"><sub>README design inspired by <a href="https://github.com/nmdra/Dotfiles">nmdra/Dotfiles</a>.</sub></p>
