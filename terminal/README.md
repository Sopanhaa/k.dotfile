# Terminal Setup

Terminal setup for **Kubuntu 26.04 LTS**.

## 1. Update the System

```bash
sudo apt update
sudo apt upgrade -y
```

## 2. Install BlexMono Nerd Font

Download `BlexMono.zip` from [Nerd Fonts releases](https://github.com/ryanoasis/nerd-fonts/releases), extract it to `~/.local/share/fonts`, and refresh the font cache:

```bash
mkdir -p ~/.local/share/fonts
fc-cache -f
fc-list | grep -i blex
```

## 3. Install Ghostty

```bash
sudo apt install -y ghostty
ghostty --version
```

Configuration: `~/.config/ghostty/config`

## 4. Install Fish

```bash
sudo apt install -y fish
mkdir -p ~/.config/fish
touch ~/.config/fish/config.fish
fish
```

Verify and set Fish as the default shell:

```fish
fish --version
```

```bash
chsh -s "$(which fish)"
```

Log out and back in to use Fish in new terminal sessions.

## 5. Install Fisher

Run inside Fish:

```fish
curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source
fisher install jorgebucaran/fisher
fisher list
```

## 6. Install Tide

Run inside Fish:

```fish
fisher install IlanCosman/tide@v6
tide configure
```

Choose BlexMono Nerd Font when configuring the prompt.

## 7. Install tmux

```bash
sudo apt install -y tmux
tmux -V
```

Configuration: `~/.config/tmux/tmux.conf`

## 8. Optional Tools

| Tool | Purpose |
| --- | --- |
| [z for Fish](https://github.com/jethrokuan/z) | Directory jumping |
| [eza](https://github.com/eza-community/eza) | Modern `ls` |
| [fzf.fish](https://github.com/PatrickF1/fzf.fish) | Fuzzy finder |
| [ghq](https://github.com/x-motemen/ghq) | Repository organizer |
| [Neovim](https://neovim.io/doc/) | Text editor |
| [LazyGit](https://github.com/jesseduffield/lazygit) | Git terminal interface |

## 9. Verify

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

Keep tokens, local paths, and machine-specific values out of Git.
