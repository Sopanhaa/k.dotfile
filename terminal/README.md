# Terminal

## Overview

This directory organizes future terminal configuration files and notes. No application configuration files have been imported.

Tool status and the implementation plan are tracked in the [terminal and shell roadmap](../docs/roadmap.md).

## Existing tools (documented)

| Tool | Purpose | Official documentation |
| --- | --- | --- |
| Ghostty | Terminal emulator | [Ghostty](https://ghostty.org/docs) |
| Fish | Interactive shell | [Fish](https://fishshell.com/docs/current/) |
| Fisher | Fish plugin manager | [Fisher](https://github.com/jorgebucaran/fisher) |
| Tide | Fish prompt | [Tide](https://github.com/IlanCosman/tide) |
| tmux | Terminal multiplexer | [tmux](https://github.com/tmux/tmux/wiki) |
| Neovim | Text editor | [Neovim](https://neovim.io/doc/) |
| LazyGit | Git terminal interface | [LazyGit](https://github.com/jesseduffield/lazygit) |

Each tool has a dedicated subdirectory for its future configuration.

## Planned tools (not installed)

| Tool | Purpose | Official documentation |
| --- | --- | --- |
| BlexMono Nerd Font | Terminal and prompt font | [Nerd Fonts](https://www.nerdfonts.com/) |
| z for Fish | Directory jumping | [z](https://github.com/jethrokuan/z) |
| eza | Modern `ls` replacement | [eza](https://github.com/eza-community/eza) |
| ghq | Remote repository organizer | [ghq](https://github.com/x-motemen/ghq) |
| fzf.fish | Fuzzy finder integration for Fish | [fzf.fish](https://github.com/PatrickF1/fzf.fish) |

## Optional tools (under evaluation)

| Tool | Purpose | Official documentation |
| --- | --- | --- |
| herdr | Terminal workspace manager for AI coding agents; Linux supported, see the [evaluation notes](../docs/roadmap.md#herdr-evaluation) | [herdr](https://herdr.dev/) |

## Installation

See the [installation guide](../docs/installation.md). Installed versions, package sources, and dependencies require verification. Follow the [implementation order](../docs/roadmap.md#implementation-order) in the roadmap.

## Configuration

Add only the smallest configuration needed to reproduce a verified setup. Document each file's purpose and destination. Exclude shell history, tokens, credentials, machine-local paths, and other private data.

## Verification

- [ ] Confirm the installed tools and versions.
- [ ] Complete the roadmap phases in dependency order.
- [ ] Document the Fish, Fisher, and Tide setup in dependency order.
- [ ] Test each configuration before committing it.

## Troubleshooting

Record confirmed problems and solutions in the [troubleshooting guide](../docs/troubleshooting.md).
