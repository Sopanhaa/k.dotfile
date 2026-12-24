# Post-Installation Setup

## Overview

after-installation checklist for Ubuntu Desktop and Kubuntu.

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
| `git` | Manage source code and work with GitHub/GitLab |
| `curl` | Test APIs and make HTTP requests |
| `wget` | Download files from URLs |
| `unzip` | Extract ZIP files |
| `fastfetch` | View basic system information |
| `btop` | Monitor CPU, memory, disks, network, and processes |

> **Note:** `fastfetch` is available in the official repositories on Ubuntu 24.10 and later. On Ubuntu 24.04 LTS, install it from the [upstream releases](https://github.com/fastfetch-cli/fastfetch/releases) or use `neofetch` instead.

## 3. Optional: Install Flatpak

Install Flatpak only if you plan to use Flatpak applications:

```bash
sudo apt install -y flatpak
```

Add the Flathub app repository:

```bash
sudo flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
```
Official Flatpak websites
- Flatpak - Official website
- Flatpak setup instructions for different Linux distributions
- Flathub - Browse and install Linux applications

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