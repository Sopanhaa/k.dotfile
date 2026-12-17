# Terminal and shell roadmap

## Overview

This roadmap plans the terminal, shell, font, and command-line utility setup for the target Kubuntu 26.04 LTS environment (KDE Plasma 6, Wayland).

> **Status:** Planning document. Tools marked *planned* or *optional* are not installed. Installation commands below come from official documentation and must be verified on the target system before being moved into the [installation guide](installation.md).

## Tool status

### Existing tools (documented)

These tools are already recorded in the repository inventory. Installation is not yet verified.

| Tool | Purpose | Official documentation |
| --- | --- | --- |
| Ghostty | Terminal emulator | [Ghostty](https://ghostty.org/docs) |
| Fish | Interactive shell | [Fish](https://fishshell.com/docs/current/) |
| Fisher | Fish plugin manager | [Fisher](https://github.com/jorgebucaran/fisher) |
| Tide | Fish prompt | [Tide](https://github.com/IlanCosman/tide) |
| tmux | Terminal multiplexer | [tmux](https://github.com/tmux/tmux/wiki) |
| Neovim | Text editor | [Neovim](https://neovim.io/doc/) |
| LazyGit | Git terminal interface | [LazyGit](https://github.com/jesseduffield/lazygit) |

### Planned tools

Approved for implementation in the order below.

| Tool | Purpose | Official documentation |
| --- | --- | --- |
| BlexMono Nerd Font | Terminal and prompt font with icons | [Nerd Fonts](https://www.nerdfonts.com/) |
| z for Fish | Directory jumping | [z](https://github.com/jethrokuan/z) |
| eza | Modern `ls` replacement | [eza](https://github.com/eza-community/eza) |
| ghq | Remote repository organizer | [ghq](https://github.com/x-motemen/ghq) |
| fzf.fish | Fuzzy finder integration for Fish | [fzf.fish](https://github.com/PatrickF1/fzf.fish) |

### Optional tools

| Tool | Purpose | Official documentation |
| --- | --- | --- |
| herdr | Terminal workspace manager for AI coding agents | [herdr](https://herdr.dev/) |

See [herdr evaluation](#herdr-evaluation) before adopting it.

## Implementation order

Order is dependency-driven. Do not skip ahead; later tools depend on earlier ones.

### Phase 1 — Foundation

1. **BlexMono Nerd Font** — required for Tide icons and the Ghostty font setting.
2. **Ghostty** — terminal emulator.
3. **Fish** — shell.

### Phase 2 — Prompt and plugins

4. **Fisher** — required to install every Fish plugin below.
5. **Tide** — prompt; requires a Nerd Font (step 1).
6. **z for Fish** — directory jumping plugin.

### Phase 3 — Utilities

7. **tmux** — multiplexer; already documented, verification only.
8. **eza** — `ls` replacement; expose through Fish aliases.
9. **fzf.fish** — requires the `fzf`, `fd`, and `bat` system packages first.
10. **ghq** — requires a Go toolchain first.

### Phase 4 — Optional evaluation

11. **herdr** — evaluate only after phases 1–3 are verified. See below.

## Documentation requirements

Before a tool is marked *verified*, document all four areas:

- **Installation:** validated command and source added to the [installation guide](installation.md).
- **Configuration:** file, destination path, and purpose in the [configuration guide](configuration-guide.md) (or note "no configuration required").
- **Verification:** the check command below, run and recorded with date and version.
- **Troubleshooting:** confirmed issues recorded in the [troubleshooting guide](troubleshooting.md) using its issue template.

Planned installation sources and verification checks (from official documentation, pending verification on the target system):

| Tool | Planned installation (Kubuntu) | Configuration destination | Verification check |
| --- | --- | --- | --- |
| BlexMono Nerd Font | Download `BlexMono.zip` from [nerd-fonts releases](https://github.com/ryanoasis/nerd-fonts/releases) into `~/.local/share/fonts/`, then `fc-cache -f` | Referenced by Ghostty `font-family` | `fc-list \| grep -i blex` |
| Ghostty | Ubuntu repository: `sudo apt install ghostty` (official package from 26.04; see [Ghostty binary packages](https://ghostty.org/docs/install/binary)) | `~/.config/ghostty/config` | `ghostty --version` |
| Fish | Official PPA `ppa:fish-shell/release-4`, or the Ubuntu universe package (see [fishshell.com](https://fishshell.com/)) | `~/.config/fish/config.fish` | `fish --version` |
| Fisher | Official installer: `curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish \| source && fisher install jorgebucaran/fisher` | `~/.config/fish/functions/`, `~/.config/fish/fish_plugins` | `fisher list` |
| Tide | `fisher install IlanCosman/tide@v6` | Universal variables set by `tide configure`; record choices, do not commit `fish_variables` | Prompt renders Nerd Font glyphs correctly |
| z for Fish | `fisher install jethrokuan/z` | No configuration required | `type z` inside Fish |
| tmux | Ubuntu repository: `sudo apt install tmux` | `~/.config/tmux/tmux.conf` | `tmux -V` |
| eza | Ubuntu repository: `sudo apt install eza`; fallback: official `deb.gierens.de` apt repository (see [eza INSTALL](https://github.com/eza-community/eza/blob/main/INSTALL.md)) | Aliases in `config.fish` | `eza --version` |
| fzf.fish | `sudo apt install fzf fd-find bat`, then `fisher install PatrickF1/fzf.fish` | Bindings and variables in `config.fish` | `fzf --version`; bindings respond |
| ghq | `go install github.com/x-motemen/ghq@latest` (requires Go; ensure `~/go/bin` is on `PATH`) | `ghq.root` in Git configuration | `ghq --version` |
| herdr | Official installer from [herdr.dev](https://herdr.dev/) — review the script before running | Per official documentation, after evaluation | `herdr --version` |

## herdr evaluation

Findings from official sources ([herdr.dev](https://herdr.dev/), [herdrdev/herdr](https://github.com/herdrdev/herdr)):

- **Linux compatibility: yes.** Prebuilt binaries for Linux x86-64 and ARM64, plus the terminal TUI. Install methods: official install script, Homebrew, Nix, or manual.
- The **desktop app** additionally requires a desktop session and a working **Vulkan** driver. On this machine, confirm Vulkan works with the NVIDIA driver (`vulkaninfo --summary`) before installing the app. The terminal TUI has no such requirement.
- The project is **young** (first public release March 2026). Expect rapid changes; record exact installed versions.
- It **overlaps with tmux** (persistent sessions, workspace management). Decide which tool owns session management to avoid duplicate tooling.
- The installer is a `curl | sh` script. Review it before execution and record the installed version.

Decision checklist:

- [ ] Confirm the use case (managing AI coding agent terminals) is not already covered by tmux.
- [ ] Test the herdr TUI on Kubuntu 26.04 under Wayland inside Ghostty.
- [ ] If adopting the desktop app, verify Vulkan support with the NVIDIA driver.
- [ ] Record the decision here and update the tool status above.

## References

- [Ghostty installation](https://ghostty.org/docs/install/binary)
- [Fish shell](https://fishshell.com/) · [Fisher](https://github.com/jorgebucaran/fisher) · [Tide](https://github.com/IlanCosman/tide) · [z for Fish](https://github.com/jethrokuan/z) · [fzf.fish](https://github.com/PatrickF1/fzf.fish)
- [eza installation](https://github.com/eza-community/eza/blob/main/INSTALL.md) · [ghq](https://github.com/x-motemen/ghq) · [tmux](https://github.com/tmux/tmux/wiki)
- [Nerd Fonts](https://www.nerdfonts.com/) · [herdr](https://herdr.dev/)

Tool selection inspired by [craftzdog/dotfiles](https://github.com/craftzdog/dotfiles). No configuration files were copied from reference repositories.
