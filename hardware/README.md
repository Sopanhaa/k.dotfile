# Hardware

## Overview

Hardware installation and configuration documentation for MSI Thin 15 B12UCX running Kubuntu 26.04 LTS.

## Hardware Specifications

- CPU: Intel Core i5-12450H
- GPU: Intel UHD Graphics + NVIDIA RTX 2050 4GB
- RAM: 16GB

## Areas

| Directory | Description |
|---|---|
| `nvidia/` | NVIDIA driver installation and GPU configuration |
| `graphics/` | Intel graphics, hybrid graphics, Wayland and X11 |

## Installation and Configuration

### 1. NVIDIA Driver

Check available drivers:

```bash
ubuntu-drivers devices
```

Install the recommended driver using Ubuntu's driver management:

```bash
sudo ubuntu-drivers install
```

Reboot:

```bash
sudo reboot
```

### 2. Verify NVIDIA

```bash
nvidia-smi
```

### 3. Configure NVIDIA PRIME

Check graphics mode:

```bash
prime-select query
```

Set On-Demand mode:

```bash
sudo prime-select on-demand
sudo reboot
```

### 4. Run an Application Using NVIDIA

```bash
__NV_PRIME_RENDER_OFFLOAD=1 \
__GLX_VENDOR_LIBRARY_NAME=nvidia \
application-name
```

## Troubleshooting

Check GPU and driver:

```bash
nvidia-smi
lspci -nnk | grep -A 3 -E "VGA|3D"
lsmod | grep nvidia
```

## References

- [NVIDIA Documentation](https://docs.nvidia.com/)
- [Ubuntu NVIDIA Drivers](https://ubuntu.com/server/docs/nvidia-drivers-installation/)
- [Kubuntu](https://kubuntu.org/)
- [MSI](https://www.msi.com/)
