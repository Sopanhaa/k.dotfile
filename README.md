# k.dotfile

*My personal dotfiles and documentation for Kubuntu 26.04 LTS*

[![OS](https://img.shields.io/badge/OS-Kubuntu_26.04-blue.svg)](https://kubuntu.org/)
[![Desktop](https://img.shields.io/badge/Desktop-KDE_Plasma-1D99F3.svg)](https://kde.org/)
[![Editor](https://img.shields.io/badge/Editor-Neovim%20%2F%20VS_Code-blue.svg)](https://neovim.io/)
[![Shell](https://img.shields.io/badge/Shell-Fish-orange.svg)](https://fishshell.com/)
[![Terminal](https://img.shields.io/badge/Terminal-Ghostty-black.svg)](https://ghostty.org/)
[![Font](https://img.shields.io/badge/Font-BlexMono_Nerd_Font-lightgrey.svg)](https://www.nerdfonts.com/)

## Repository Structure

```text
k.dotfile/
├── terminal/      # Terminal, shell, font, and CLI tool notes & future configs
├── development/   # Git and Docker documentation and future configs
├── hardware/      # NVIDIA setup script, reports, and graphics docs
├── docs/          # Roadmaps and planning notes
├── scripts/       # Maintenance script guidelines and future scripts
├── README.md
├── LICENSE
└── .gitignore
```

## Terminal Setup

- [Ghostty](https://ghostty.org/docs) — Terminal emulator
- [tmux](https://github.com/tmux/tmux/wiki) — Terminal multiplexer
- [Neovim](https://neovim.io/doc/) — Text editor
- [LazyGit](https://github.com/jesseduffield/lazygit) — Git terminal interface

## Fonts

- [BlexMono Nerd Font](https://www.nerdfonts.com/) — Terminal and prompt font with icons (planned)

## Shell Setup (Kubuntu / Linux)

- [Fish](https://fishshell.com/docs/current/) — Interactive shell
- [Fisher](https://github.com/jorgebucaran/fisher) — Fish plugin manager
- [Tide](https://github.com/IlanCosman/tide) — Fish prompt
- [z for Fish](https://github.com/jethrokuan/z) — Directory jumping (planned)
- [eza](https://github.com/eza-community/eza) — Modern `ls` replacement (planned)
- [ghq](https://github.com/x-motemen/ghq) — Remote repository organizer (planned)
- [fzf.fish](https://github.com/PatrickF1/fzf.fish) — Fuzzy finder integration for Fish (planned)

See [terminal/README.md](terminal/README.md) for requirements, setup steps, and usage notes, and [docs/roadmap.md](docs/roadmap.md) for installation order and verification status.

---

## Hardware Setup (NVIDIA Driver & PRIME)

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

> **Note:** If the NVIDIA driver is already installed and working, skip the installation step.

See [hardware/README.md](hardware/README.md) and [hardware/nvidia/README.md](hardware/nvidia/README.md) for details, safety checks, and rollback steps.

---

## Documentation

- [Terminal](terminal/README.md) — Tool requirements, setup steps, and usage notes
- [Development](development/README.md) — Git and Docker setup
- [Hardware](hardware/README.md) — MSI Thin 15 B12UCX specs, NVIDIA setup, and troubleshooting
- [NVIDIA Setup](hardware/nvidia/README.md) — `setup-nvidia.sh` usage, safety checks, and rollback
- [Scripts](scripts/README.md) — Maintenance script guidelines
- [Terminal and shell roadmap](docs/roadmap.md) — Implementation order and verification checklist

---

## References & License

- Tooling and documentation structure inspired by [craftzdog/dotfiles](https://github.com/craftzdog/dotfiles)
- README badge design inspired by [nmdra/Dotfiles](https://github.com/nmdra/Dotfiles)
- Released under the [MIT License](LICENSE)
