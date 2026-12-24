# Terminal

Terminal, shell, font, and CLI setup for **Kubuntu 26.04 LTS**.

No application configuration files have been imported yet.

## Tools

| Tool | Purpose |
| --- | --- |
| [Ghostty](https://ghostty.org/docs) | Terminal emulator |
| [tmux](https://github.com/tmux/tmux/wiki) | Terminal multiplexer |
| [Neovim](https://neovim.io/doc/) | Text editor |
| [LazyGit](https://github.com/jesseduffield/lazygit) | Git terminal interface |
| [Fish](https://fishshell.com/docs/current/) | Interactive shell |
| [Fisher](https://github.com/jorgebucaran/fisher) | Fish plugin manager |
| [Tide](https://github.com/IlanCosman/tide) | Fish prompt |

## Basic Setup

Install the core tools:

```bash
sudo apt install -y fish tmux
```

Install Fisher:

```fish
curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source
fisher install jorgebucaran/fisher
```

Install Tide:

```fish
fisher install IlanCosman/tide@v6
```

## Font

[BlexMono Nerd Font](https://www.nerdfonts.com/) is planned for terminal prompts and icons.

```bash
fc-cache -f
fc-list | grep -i blex
```

## Planned Tools

- [z for Fish](https://github.com/jethrokuan/z) — Directory jumping
- [eza](https://github.com/eza-community/eza) — Modern `ls`
- [fzf.fish](https://github.com/PatrickF1/fzf.fish) — Fuzzy finder
- [ghq](https://github.com/x-motemen/ghq) — Repository organizer

## Notes

- Keep tokens, local paths, and machine-specific values out of Git.
- Verify each tool before marking it as validated.
- See the [terminal and shell roadmap](../docs/roadmap.md) for planned setup and verification steps.
