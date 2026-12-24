# After Installation Setup

For **Ubuntu Desktop** and **Kubuntu**, using **APT**.

## 1. Update the System

```bash
sudo apt update
sudo apt upgrade -y
```

Reboot if the updates install a new kernel or request one:

```bash
sudo reboot
```

## 2. Install Essential Tools

```bash
sudo apt install -y git curl wget unzip fastfetch btop
```

| Package | Purpose |
| --- | --- |
| [`git`](https://git-scm.com/) | Source control |
| [`curl`](https://curl.se/) | HTTP requests and API testing |
| [`wget`](https://www.gnu.org/software/wget/) | Download files |
| [`unzip`](https://infozip.sourceforge.net/) | Extract ZIP files |
| [`fastfetch`](https://github.com/fastfetch-cli/fastfetch) | System information |
| [`btop`](https://github.com/aristocratos/btop) | System monitoring |

> `fastfetch` is available in Ubuntu 24.10+. On Ubuntu 24.04 LTS, use [GitHub Releases](https://github.com/fastfetch-cli/fastfetch/releases?utm_source=chatgpt.com) or `neofetch`.

## 3. Optional Install Flatpak

Installs Flatpak:

```bash
sudo apt install -y flatpak
sudo flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
```
Add Flathub Repository:

```bash
sudo flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
```
Official resources:

- [Flatpak website](https://flatpak.org/)
- [Flatpak setup instructions](https://flatpak.org/setup/)
- [Flathub applications](https://flathub.org/)

Select your Linux distribution on the setup page for distribution-specific instructions.

## 4. Verify

```bash
git --version
curl --version
wget --version
fastfetch
btop
```
