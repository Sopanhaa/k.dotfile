# Terminal

Documentation for the terminal, shell, font, and CLI workflow on Kubuntu 26.04 LTS (KDE Plasma 6, Wayland). No application configuration files have been imported into this directory yet.

> **Status:** Setup commands below are based on official documentation and are tracked in the [terminal and shell roadmap](../docs/roadmap.md). Verify each tool on the target system before marking it validated.

## Requirements

- **OS:** Kubuntu 26.04 LTS (KDE Plasma 6, Wayland)
- **System dependencies (for planned tools):**
  - `fzf`, `fd-find`, `bat` — required by `fzf.fish`
  - Go toolchain (`~/go/bin` on `PATH`) — required to build/install `ghq`
  - True-color terminal support and a Nerd Font — required for prompt glyphs and editor rendering

## Fonts

- **[BlexMono Nerd Font](https://www.nerdfonts.com/)** *(planned)* — Terminal and prompt font with icons.
  - Install: Download `BlexMono.zip` from [nerd-fonts releases](https://github.com/ryanoasis/nerd-fonts/releases) into `~/.local/share/fonts/`, then run `fc-cache -f`.
  - Verify: `fc-list | grep -i blex`

## Terminal Setup

| Tool | Purpose | Planned Install (Kubuntu) | Config Path | Status |
| --- | --- | --- | --- | --- |
| [Ghostty](https://ghostty.org/docs) | Terminal emulator | `sudo apt install ghostty` | `~/.config/ghostty/config` | Documented |
| [tmux](https://github.com/tmux/tmux/wiki) | Terminal multiplexer | `sudo apt install tmux` | `~/.config/tmux/tmux.conf` | Documented |
| [Neovim](https://neovim.io/doc/) | Text editor | Verify source on system | `~/.config/nvim/` | Documented |
| [LazyGit](https://github.com/jesseduffield/lazygit) | Git terminal interface | Verify source on system | `~/.config/lazygit/` | Documented |

### Optional Evaluation

- **[herdr](https://herdr.dev/)** *(optional)* — Terminal workspace manager for AI coding agents. See the [herdr evaluation](../docs/roadmap.md#herdr-evaluation) before adopting it to avoid overlapping with `tmux`.

## Shell Setup (Fish)

Install in dependency order:

1. **[Fish](https://fishshell.com/docs/current/)** *(documented)* — Interactive shell (`~/.config/fish/config.fish`)
   - Source: `ppa:fish-shell/release-4` or Ubuntu universe package
   - Verify: `fish --version`
2. **[Fisher](https://github.com/jorgebucaran/fisher)** *(documented)* — Fish plugin manager
   - Install: `curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher`
   - Verify: `fisher list`
3. **[Tide](https://github.com/IlanCosman/tide)** *(documented)* — Fish prompt (requires BlexMono Nerd Font)
   - Install: `fisher install IlanCosman/tide@v6`
   - Note: Record `tide configure` choices rather than committing `fish_variables`.
4. **[z for Fish](https://github.com/jethrokuan/z)** *(planned)* — Directory jumping
   - Install: `fisher install jethrokuan/z`
   - Verify: `type z`
5. **[eza](https://github.com/eza-community/eza)** *(planned)* — Modern `ls` replacement
   - Install: `sudo apt install eza` (fallback: [deb.gierens.de](https://github.com/eza-community/eza/blob/main/INSTALL.md))
   - Config: Aliases in `config.fish`
6. **[fzf.fish](https://github.com/PatrickF1/fzf.fish)** *(planned)* — Fuzzy finder integration for Fish
   - Install: `sudo apt install fzf fd-find bat && fisher install PatrickF1/fzf.fish`
   - Config: Bindings and variables in `config.fish`
7. **[ghq](https://github.com/x-motemen/ghq)** *(planned)* — Remote repository organizer
   - Install: `go install github.com/x-motemen/ghq@latest`
   - Config: `ghq.root` in Git config

## Usage Notes

- Keep machine-specific or sensitive values (tokens, local paths, `fish_variables`) out of Git.
- Record confirmed issues, resolutions, and rollback steps alongside each tool once tested.
- Check the [terminal and shell roadmap](../docs/roadmap.md) for the full four-area verification criteria (installation, configuration, verification, troubleshooting).

## References

- [Terminal and shell roadmap](../docs/roadmap.md)
- Structure and tool selection inspired by [craftzdog/dotfiles](https://github.com/craftzdog/dotfiles)
