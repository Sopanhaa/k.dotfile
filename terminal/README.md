# Terminal

Step-by-step setup for **Kubuntu 26.04 LTS**.
No application configuration files have been imported yet.

## 1. Update the System

```bash
sudo apt update
sudo apt upgrade -y
```

## 2. Install Ghostty

```bash
sudo apt install -y ghostty
```
Verify Ghostty: 

```bash 
ghostty --version
```
Configuration: `~/.config/ghostty/config`

## 3. Install Fish

```bash
sudo apt install -y fish
```

Create the config and start Fish:

```bash
mkdir -p ~/.config/fish
touch ~/.config/fish/config.fish
fish
```

Verify Fish:

```fish
fish --version
```

Set Fish as the default shell:

```bash
chsh -s "$(which fish)"
```

Log out and back in to use Fish in new terminal sessions.

## 4. Install Font

Download `BlexMono.zip` from [Nerd Fonts releases](https://github.com/ryanoasis/nerd-fonts/releases), extract it to `~/.local/share/fonts`, then refresh the font cache:

```bash
mkdir -p ~/.local/share/fonts
fc-cache -f
fc-list | grep -i blex
```

## 5. Install Fisher

Run inside Fish:

```fish
curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source
```
Verify Fisher:

```fish
fisher install jorgebucaran/fisher
fisher list
```
## 6. Install Tide

Run inside Fish:

```fish
fisher install IlanCosman/tide@v6
tide configure
```

Choose the BlexMono Nerd Font when Tide asks for a prompt font.

## 7. Install tmux

```bash
sudo apt install -y tmux
```
Verify tmux: 

```bash
tmux -V
```
Configuration: `~/.config/tmux/tmux.conf`

## 8. Optional Tools

Install only after the core setup is verified:

| Tool | Purpose | Install |
| --- | --- | --- |
| [z for Fish](https://github.com/jethrokuan/z) | Directory jumping | `fisher install jethrokuan/z` |
| [eza](https://github.com/eza-community/eza) | Modern `ls` replacement | `sudo apt install -y eza` |
| [fzf.fish](https://github.com/PatrickF1/fzf.fish) | Fuzzy finder for Fish | `sudo apt install -y fzf fd-find bat`<br>`fisher install PatrickF1/fzf.fish` |
| [ghq](https://github.com/x-motemen/ghq) | Organize remote Git repositories | Install Go, then `go install github.com/x-motemen/ghq@latest` |
| [Neovim](https://neovim.io/doc/) | Terminal text editor | Follow the [official installation guide](https://neovim.io/doc/user/) |
| [LazyGit](https://github.com/jesseduffield/lazygit) | Terminal Git interface | Follow the [official installation guide](https://github.com/jesseduffield/lazygit#installation) |

## 9. Verify the Setup

```bash
fish --version
ghostty --version
tmux -V
fc-list | grep -i blex
```

Inside Fish:

```fish
fisher list
type tide
```

## Notes

- Keep tokens, local paths, and machine-specific values out of Git.
- Do not continue to the next step if the current tool fails verification.
- See the [terminal and shell roadmap](../docs/roadmap.md) for the full planned tool list.
