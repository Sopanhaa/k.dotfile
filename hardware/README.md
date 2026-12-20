# Hardware

## Overview

Hardware documentation and setup scripts for the MSI Thin 15 B12UCX running Kubuntu 26.04 LTS.

Only verified configurations are documented as active. Planned areas are marked separately.

## Hardware Specifications

| Component | Value |
| --- | --- |
| Laptop | MSI Thin 15 B12UCX |
| OS | Kubuntu 26.04 LTS (KDE, Wayland, kernel `7.0.0-48-generic`) |
| CPU | Intel Core i5-12450H |
| Integrated GPU | Intel UHD Graphics (`i915` driver) |
| Dedicated GPU | NVIDIA GeForce RTX 2050 4GB (`nvidia` driver) |
| RAM | 16GB |
| NVIDIA Driver | `620.73.04` (`nvidia-driver-620-open`, Open Kernel Module) |
| PRIME Mode | On-Demand (`on-demand`) |

## Directory Structure

| Directory | Status | Description |
| --- | --- | --- |
| [`nvidia/`](nvidia/) | Existing | Verified NVIDIA driver setup script (`setup-nvidia.sh`), modules, logs, reports, and documentation |
| [`graphics/`](graphics/) | Planned | Intel graphics, hybrid graphics, Wayland, and X11 configuration |

## Installation and Configuration

### Recommended Tool (`nvidia/setup-nvidia.sh`)

Run a read-only inspection first:

```bash
cd hardware/nvidia
./setup-nvidia.sh --check
```

Install Ubuntu's recommended driver or switch PRIME mode with confirmation prompts:

```bash
sudo ./setup-nvidia.sh --install-driver
sudo ./setup-nvidia.sh --prime on-demand
sudo reboot
```

See [`nvidia/README.md`](nvidia/README.md) for safety rules, options, and rollback steps.

### Basic Ubuntu Commands

Check available drivers and install the recommended one:

```bash
ubuntu-drivers devices
sudo ubuntu-drivers install
sudo reboot
```

Set PRIME to On-Demand:

```bash
sudo prime-select on-demand
sudo reboot
```

Run an application on the NVIDIA GPU (X11 GLX):

```bash
__NV_PRIME_RENDER_OFFLOAD=1 \
__GLX_VENDOR_LIBRARY_NAME=nvidia \
application-name
```

For Vulkan or EGL applications, `__NV_PRIME_RENDER_OFFLOAD=1` is the primary variable. On Wayland, verify which GPU the application uses.

## Verification

Check driver communication, PRIME mode, PCI bindings, and loaded kernel modules:

```bash
nvidia-smi
prime-select query
lspci -nnk | grep -A 3 -E "VGA|3D"
lsmod | grep -E "nvidia|i915"
```

Generate a diagnostic report with the local script:

```bash
./hardware/nvidia/setup-nvidia.sh --report
```

## Troubleshooting

- **Driver or library mismatch**: Compare user-space and kernel-module versions, then reboot if packages were updated:

  ```bash
  modinfo -F version nvidia
  cat /proc/driver/nvidia/version
  ```

- **GPU not detected**: Check PCI bindings and whether `nouveau` is loaded instead of `nvidia`:

  ```bash
  lspci -Dnnk
  lsmod | grep -E "nvidia|nouveau|i915"
  ```

- **PRIME mode issue**: Check or reset to On-Demand from a text console:

  ```bash
  prime-select query
  sudo prime-select on-demand
  sudo reboot
  ```

- **Detailed diagnostics**: See [`nvidia/README.md`](nvidia/README.md) or generate a report with `./hardware/nvidia/setup-nvidia.sh --report`.

## References

- [NVIDIA Documentation](https://docs.nvidia.com/)
- [NVIDIA 620.73.04: Open Linux Kernel Modules](https://download.nvidia.com/XFree86/Linux-x86_64/620.73.04/README/kernel_open.html)
- [NVIDIA 620.73.04: PRIME Render Offload](https://download.nvidia.com/XFree86/Linux-x86_64/620.73.04/README/primerenderoffload.html)
- [NVIDIA System Management Interface](https://developer.nvidia.com/system-management-interface)
- [Ubuntu: Install NVIDIA Drivers](https://ubuntu.com/os/docs/latest/how-to/graphical-interface/gpu-drivers/install-nvidia-drivers)
- [Ubuntu: Troubleshoot NVIDIA GPU and Drivers](https://ubuntu.com/os/docs/latest/how-to/graphical-interface/gpu-drivers/troubleshoot-nvidia/)
- [Kubuntu](https://kubuntu.org/)
- [MSI](https://www.msi.com/)
