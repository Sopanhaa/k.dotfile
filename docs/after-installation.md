# After Installation Setup

- Applies to: Ubuntu Desktop and Kubuntu
- Package manager: APT

## 1. Update the System

```bash
sudo apt update
sudo apt upgrade -y
```

## 2. Install Essential Tools

```bash
sudo apt install -y \
    git \
    curl \
    wget \
    unzip \
    fastfetch \
    btop
```

| Package | Why install it? |
| --- | --- |
| [`git`](https://git-scm.com/) | Manage source code and work with GitHub/GitLab |
| [`curl`](https://curl.se/) | Test APIs and make HTTP requests |
| [`wget`](https://www.gnu.org/software/wget/) | Download files from URLs |
| [`unzip`](https://infozip.sourceforge.net/) | Extract ZIP files |
| [`fastfetch`](https://github.com/fastfetch-cli/fastfetch) | View basic system information |
| [`btop`](https://github.com/aristocratos/btop) | Monitor CPU, memory, disks, network, and processes |

> **Note:** `fastfetch` is available in Ubuntu 24.10+. For Ubuntu 24.04 LTS, install it from [GitHub Releases](https://github.com/fastfetch-cli/fastfetch/releases?utm_source=chatgpt.com) or use `neofetch`.

## 3. Optional: Install Flatpak

Install Flatpak if you to use Flatpak applications:

```bash
sudo apt install -y flatpak
```

Add the Flathub app repository:

```bash
sudo flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
```
### Official Flatpak websites

- [Flatpak - Official website](https://flatpak.org/)
- [Flatpak setup instructions for different Linux distributions](https://flatpak.org/setup/)
- [Flathub - Browse and install Linux applications](https://flathub.org/)

Installation instructions differ by distribution. Visit the official Flatpak setup page and select your Linux distribution.

## 4. Verify the Setup

```bash
git --version
curl --version
wget --version
fastfetch
btop
```
Restart if the updates include a new kernel or the system requests one:

```bash
sudo reboot
```