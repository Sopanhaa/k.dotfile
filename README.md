<h1 align="center">k.dotfile</h1>

<p align="center">
  <i>My personal dotfiles and documentation</i>
</p>

<!-- <p align="center">
  <a href="https://kubuntu.org"><img src="https://img.shields.io/badge/Kubuntu_26.04_LTS-0079C1?style=flat-square&logo=kubuntu&logoColor=white" alt="Kubuntu 26.04 LTS"></a>
  <a href="https://kde.org/plasma-desktop/"><img src="https://img.shields.io/badge/KDE_Plasma_6-1D99F3?style=flat-square&logo=kdeplasma&logoColor=white" alt="KDE Plasma 6"></a>
  <a href="https://wayland.freedesktop.org"><img src="https://img.shields.io/badge/Wayland-FFBC00?style=flat-square&logo=wayland&logoColor=black" alt="Wayland"></a>
  <a href="https://ghostty.org"><img src="https://img.shields.io/badge/Ghostty-3551F3?style=flat-square&logo=ghostty&logoColor=white" alt="Ghostty"></a>
  <a href="https://fishshell.com"><img src="https://img.shields.io/badge/Fish-34C534?style=flat-square&logo=fishshell&logoColor=white" alt="Fish"></a>
  <a href="https://neovim.io"><img src="https://img.shields.io/badge/Neovim-57A143?style=flat-square&logo=neovim&logoColor=white" alt="Neovim"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue?style=flat-square" alt="MIT License"></a>
</p> -->

[![Distro](https://img.shields.io/badge/OS-Kubuntu_26.04-blue.svg)](https://kubuntu.org/)
[![Desktop](https://img.shields.io/badge/Desktop-KDE_Plasma-1D99F3.svg)](https://kde.org/plasma-desktop/)
[![Editor](https://img.shields.io/badge/Editor-VS_Code-blue.svg)](https://code.visualstudio.com/)
[![Shell](https://img.shields.io/badge/Shell-Fish-orange.svg)](https://fishshell.com/)
[![Terminal](https://img.shields.io/badge/Terminal-Ghostty-black.svg)](https://ghostty.org/)
[![Font](https://img.shields.io/badge/Font-BlexMono_Nerd_Font-lightgrey.svg)](https://www.nerdfonts.com/)
[![GPU](https://img.shields.io/badge/GPU-NVIDIA_RTX_2050-green.svg)](https://www.nvidia.com/)

---

## Applications

| Tool | Purpose | Official documentation |
| --- | --- | --- |
| Ghostty | Terminal emulator | [Ghostty](https://ghostty.org/docs) |
| Fish | Interactive shell | [Fish](https://fishshell.com/docs/current/) |
| Fisher | Fish plugin manager | [Fisher](https://github.com/jorgebucaran/fisher) |
| Tide | Fish prompt | [Tide](https://github.com/IlanCosman/tide) |
| tmux | Terminal multiplexer | [tmux](https://github.com/tmux/tmux/wiki) |
| Neovim | Text editor | [Neovim](https://neovim.io/doc/) |
| LazyGit | Git terminal interface | [LazyGit](https://github.com/jesseduffield/lazygit) |


<!-- ## Repository Structure

```text
k.dotfile/
├── terminal/      # Ghostty, Fish, Fisher, Tide, tmux, and LazyGit configs
├── development/   # Git and Docker documentation and configs
├── hardware/      # NVIDIA setup script, reports, and graphics docs
├── docs/          # Roadmaps and planning notes
├── scripts/       # Maintenance script notes
├── README.md
├── LICENSE
└── .gitignore
``` -->

---

### NVIDIA Driver & PRIME

**1. Check available NVIDIA drivers**

```bash
ubuntu-drivers devices
```

**2. Install the recommended driver**

```bash
sudo ubuntu-drivers install
```

**3. Configure NVIDIA PRIME (On-Demand)**

```bash
sudo prime-select on-demand
```

**4. Reboot the system**

```bash
sudo reboot
```

**5. Verify NVIDIA configuration**

```bash
nvidia-smi
prime-select query
```

**Note:** If the NVIDIA driver is already installed and working, skip the installation step.

See [hardware/README.md](hardware/README.md) for details.

---

## Documentation

- [Hardware](hardware/README.md) — MSI Thin 15 B12UCX specs, NVIDIA setup, and troubleshooting
- [NVIDIA Setup](hardware/nvidia/README.md) — `setup-nvidia.sh` usage, safety checks, and rollback
- [Terminal](terminal/README.md) — Shell and terminal setup
- [Development](development/README.md) — Git and Docker setup
- [Scripts](scripts/README.md) — Maintenance script notes
- [Terminal and shell roadmap](docs/roadmap.md)

---

## License

Released under the [MIT License](LICENSE).

<p align="center"><sub>README design inspired by <a href="https://github.com/nmdra/Dotfiles">nmdra/Dotfiles</a>.</sub></p>
