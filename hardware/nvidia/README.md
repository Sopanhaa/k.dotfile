# NVIDIA Setup for Kubuntu

Safety-first Bash tools for inspecting NVIDIA hybrid graphics, installing Ubuntu's recommended driver, configuring PRIME, and creating diagnostic reports.

Validated for the **MSI Thin 15 B12UCX** running **Kubuntu 26.04 LTS**.

## Quick Start

```bash
cd hardware/nvidia
chmod +x setup-nvidia.sh
./setup-nvidia.sh --check
```

The default action is read-only. It detects GPUs, drivers, modules, PRIME mode, and NVIDIA telemetry.

## Common Commands

```bash
./setup-nvidia.sh --help
./setup-nvidia.sh --check
./setup-nvidia.sh --report
```

Reports are saved in `reports/`.

Install the recommended Ubuntu driver:

```bash
sudo ./setup-nvidia.sh --install-driver
sudo reboot
```

Set PRIME mode:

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

## Safety

- The script never reboots automatically.
- Driver installation requires confirmation and a safe APT plan.
- It does not remove, purge, upgrade, or reinstall a working driver.
- It rejects APT plans with removals, upgrades, or DKMS fallback.
- PRIME changes require confirmation.
- The script does not edit GRUB, BIOS, firmware, or kernel parameters.
- Keep access to a text console or recovery session before making changes.

Installation uses Ubuntu's recommended NVIDIA package and matching prebuilt modules for the running generic kernel. It does not use a `.run` installer or automatically choose another driver branch.

## Troubleshooting

### Driver mismatch

```bash
./setup-nvidia.sh --report
modinfo -F version nvidia
cat /proc/driver/nvidia/version
```

If packages were updated, reboot and run `--check` again.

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

For driver rollback, review the timestamped log and `/var/log/apt/history.log` before restoring the exact previous Ubuntu package and matching kernel modules. Do not use wildcard purges or forced removal.

## Files

- `setup-nvidia.sh` — Main command
- `modules/` — Detection and configuration modules
- `logs/` — Action logs
- `reports/` — Diagnostic reports

## References

- [Ubuntu: Install NVIDIA Drivers](https://ubuntu.com/os/docs/latest/how-to/graphical-interface/gpu-drivers/install-nvidia-drivers)
- [Ubuntu: Troubleshoot NVIDIA GPU and Drivers](https://ubuntu.com/os/docs/latest/how-to/graphical-interface/gpu-drivers/troubleshoot-nvidia/)
- [NVIDIA System Management Interface](https://developer.nvidia.com/system-management-interface)
