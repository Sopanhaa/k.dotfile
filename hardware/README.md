# Hardware

Hardware setup for the **MSI Thin 15 B12UCX** running **Kubuntu 26.04 LTS**.

## Current Setup

| Component | Configuration |
| --- | --- |
| CPU | Intel Core i5-12450H |
| Integrated GPU | Intel UHD Graphics (`i915`) |
| Dedicated GPU | NVIDIA GeForce RTX 2050 4GB (`nvidia`) |
| NVIDIA Driver | `620.73.04`, Open Kernel Module |
| PRIME Mode | On-Demand |

## NVIDIA Setup

Check the system first:

```bash
cd hardware/nvidia
./setup-nvidia.sh --check
```

Install the recommended driver and enable On-Demand mode:

```bash
sudo ./setup-nvidia.sh --install-driver
sudo ./setup-nvidia.sh --prime on-demand
sudo reboot
```

See [`nvidia/README.md`](nvidia/README.md) for options, safety notes, and rollback steps.

## Verify

```bash
nvidia-smi
prime-select query
lspci -nnk | grep -A 3 -E "VGA|3D"
lsmod | grep -E "nvidia|i915"
```

Generate a diagnostic report:

```bash
./hardware/nvidia/setup-nvidia.sh --report
```

## Files

- [`nvidia/`](nvidia/) — Verified NVIDIA setup scripts and documentation
- [`graphics/`](graphics/) — Planned graphics configuration

## References

- [NVIDIA Documentation](https://docs.nvidia.com/)
- [Ubuntu NVIDIA Driver Installation](https://ubuntu.com/os/docs/latest/how-to/graphical-interface/gpu-drivers/install-nvidia-drivers)
- [Ubuntu NVIDIA Troubleshooting](https://ubuntu.com/os/docs/latest/how-to/graphical-interface/gpu-drivers/troubleshoot-nvidia/)
- [Kubuntu](https://kubuntu.org/)
