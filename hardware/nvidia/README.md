# NVIDIA Setup for Kubuntu

Safety-first tools for inspecting NVIDIA hybrid graphics, installing Ubuntu's recommended driver, configuring PRIME, and creating reports.

## Quick Start

```bash
cd hardware/nvidia
chmod +x setup-nvidia.sh
./setup-nvidia.sh --check
```

The default check is read-only.

## Commands

```bash
./setup-nvidia.sh --help
./setup-nvidia.sh --check
./setup-nvidia.sh --report
```

Install the recommended Ubuntu driver:

```bash
sudo ./setup-nvidia.sh --install-driver
sudo reboot
```

Set PRIME to On-Demand:

```bash
sudo ./setup-nvidia.sh --prime on-demand
sudo reboot
```

Available modes: `on-demand`, `nvidia`, and `intel`.

## Verify

```bash
nvidia-smi
prime-select query
lspci -nnk | grep -A 3 -E "VGA|3D"
lsmod | grep -E "nvidia|i915"
```

Reports are saved in `reports/`.

## Safety

- The script never reboots automatically.
- Driver installation requires confirmation and a safe APT plan.
- It does not remove, purge, upgrade, or reinstall a working driver.
- It rejects removals, upgrades, and DKMS fallback.
- PRIME changes require confirmation.
- Keep access to a text console or recovery session before making changes.

## Troubleshooting

### Driver mismatch

```bash
./setup-nvidia.sh --report
modinfo -F version nvidia
cat /proc/driver/nvidia/version
```

Reboot after package updates, then run `--check` again.

### GPU not detected

```bash
lspci -Dnnk
lsmod | grep -E "nvidia|nouveau|i915"
```

### PRIME problem

```bash
sudo prime-select query
sudo ./setup-nvidia.sh --prime on-demand
sudo reboot
```

### APT installation refused

```bash
sudo apt update
./setup-nvidia.sh --check
```

Do not bypass safety checks with forced APT options.

## Rollback

Restore the previous PRIME mode from `logs/changes.log`:

```bash
sudo ./setup-nvidia.sh --prime PREVIOUS_MODE
sudo reboot
```

For driver rollback, review the timestamped log and `/var/log/apt/history.log` before restoring the exact previous Ubuntu package and matching kernel modules.

## References

- [Ubuntu: Install NVIDIA Drivers](https://ubuntu.com/os/docs/latest/how-to/graphical-interface/gpu-drivers/install-nvidia-drivers)
- [Ubuntu: Troubleshoot NVIDIA GPU and Drivers](https://ubuntu.com/os/docs/latest/how-to/graphical-interface/gpu-drivers/troubleshoot-nvidia/)
- [NVIDIA System Management Interface](https://developer.nvidia.com/system-management-interface)
