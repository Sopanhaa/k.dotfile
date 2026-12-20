# NVIDIA Setup for Kubuntu

## 1. Project Overview

`setup-nvidia.sh` is a safety-first Bash tool for inspecting NVIDIA hybrid graphics, installing Ubuntu's recommended driver when requested, configuring PRIME, and creating diagnostic reports.

The default action is read-only system inspection. It does not change drivers, PRIME mode, boot configuration, or running kernel modules. Local timestamped logs are still created.

### Safety decisions

- A working driver is never reinstalled or upgraded by this tool.
- Ubuntu detects the recommended package; the script does not hardcode driver branch `620`.
- Installation uses APT with `--no-remove --no-upgrade` and a simulation before confirmation.
- APT plans containing removals, upgrades, or a DKMS fallback are rejected.
- Prebuilt NVIDIA modules for the running generic kernel are required. This avoids silently selecting DKMS packages that may need separate Secure Boot signing.
- `ubuntu-drivers install` is deliberately not called. Ubuntu documents that it may replace conflicting packages, and its NVIDIA post-install hook can select On-Demand automatically. Both behaviors conflict with this project's confirmation rules.
- PRIME changes require confirmation. The script never reboots automatically.

## 2. Supported Hardware and OS

Validated target:

| Component | Configuration |
| --- | --- |
| Laptop | MSI Thin 15 B12UCX |
| OS | Kubuntu 26.04 LTS |
| Desktop | KDE Plasma 6.6 |
| CPU | Intel Core i5-12450H |
| Integrated GPU | Intel UHD Graphics, `i915` driver |
| Dedicated GPU | NVIDIA GeForce RTX 2050 4GB |
| Kernel | Ubuntu generic kernel |
| Reference driver | 620.73.04, Open Kernel Module |
| Reference PRIME mode | On-Demand |

The reference version is not a minimum or required version. The script detects the running version and Ubuntu's current recommendation.

System-changing actions stop unless `/etc/os-release` reports Ubuntu/Kubuntu 26.04 and `uname -r` identifies a generic kernel. Read-only inspection can still be used to diagnose other systems, but it is not validated elsewhere.

## 3. Requirements

Required for inspection:

- Bash.
- Ubuntu standard tools: Coreutils, `awk`, `dpkg-query`, and `apt-cache`.
- `pciutils` for `lspci`.
- `kmod` for `modinfo`.

Detected when present, with package hints if missing:

| Command | Purpose | Ubuntu package |
| --- | --- | --- |
| `nvidia-smi` | Driver and GPU telemetry | `nvidia-utils-BRANCH` |
| `nvidia-settings` | NVIDIA graphical settings | `nvidia-settings` |
| `prime-select` | PRIME inspection/configuration | `nvidia-prime` |
| `ubuntu-drivers` | Recommended driver detection | `ubuntu-drivers-common` |

Additional requirements for changes:

- `sudo` and root privileges.
- `apt-get` and current APT package indexes.
- For driver installation, available prebuilt module packages matching both the recommended driver and running generic kernel.

The script does not install inspection dependencies automatically. Replace `BRANCH` with the selected Ubuntu driver branch when installing utilities manually.

## 4. Installation

From the repository root:

```bash
cd hardware/nvidia
chmod +x setup-nvidia.sh
./setup-nvidia.sh --help
./setup-nvidia.sh --check
```

No system-wide installation is needed. Keep `setup-nvidia.sh` and `modules/` together because the script sources modules relative to its own location.

## 5. Usage Examples

### Display help

```bash
./setup-nvidia.sh --help
```

### Inspect hardware and current configuration

```bash
./setup-nvidia.sh --check
```

Running without arguments performs the same read-only check:

```bash
./setup-nvidia.sh
```

The check detects Intel/NVIDIA PCI devices, kernel drivers and module availability, installed driver version and flavor, utilities, Ubuntu's recommendation, PRIME mode, and GPU telemetry.

### Generate a diagnostic report

```bash
./setup-nvidia.sh --report
```

Reports are saved as `reports/nvidia-report-TIMESTAMP-PID.txt`.

### Configure PRIME

```bash
sudo ./setup-nvidia.sh --prime on-demand
sudo ./setup-nvidia.sh --prime nvidia
sudo ./setup-nvidia.sh --prime intel
```

On-Demand is the default when no mode is supplied:

```bash
sudo ./setup-nvidia.sh --prime
```

If the requested mode is already active, no confirmation or change is needed. Otherwise, the script explains the change and asks for confirmation. Reboot manually afterward.

### Install Ubuntu's recommended driver

```bash
sudo ./setup-nvidia.sh --install-driver
```

Installation proceeds only when:

1. An NVIDIA GPU is detected.
2. The current driver is not working.
3. Ubuntu supplies a valid recommended NVIDIA package with an APT candidate.
4. That recommended driver package is not already installed but broken.
5. Prebuilt generic-kernel module packages are available for the running kernel.
6. The APT simulation contains no removal, upgrade, or DKMS fallback.
7. The user confirms the displayed plan.

APT may ask for its own confirmation. Review package lists carefully. The script does not run `apt update`, `apt upgrade`, package removal, package purge, `autoremove`, or a reboot.

### Output files

```text
logs/nvidia-setup-TIMESTAMP-PID.log   # Complete transcript of each action
logs/changes.log                     # Successful configuration changes only
reports/nvidia-report-TIMESTAMP-PID.txt
```

When invoked through `sudo`, new output files are assigned back to the invoking user where possible. Reports exclude GPU serial numbers, GPU UUIDs, and process lists. Review any log or report before sharing it.

## 6. Configuration Explanation

### Driver detection

The reported driver version comes from `nvidia-smi`, with `modinfo` as a fallback. The module version and license are checked independently. `Dual MIT/GPL` or `Open Kernel Module` identifies the open kernel-module flavor.

A successful `nvidia-smi` exit indicates that user space can communicate with the driver. Module availability and loaded state are reported separately because an installed module does not necessarily match the running kernel.

### Prebuilt modules

For a recommendation such as `nvidia-driver-620-open`, the installer derives packages like:

```text
linux-modules-nvidia-620-open-generic
linux-modules-nvidia-620-open-RUNNING-KERNEL
nvidia-driver-620-open
```

These names are derived at runtime, not fixed to branch 620. If Ubuntu does not offer the required packages, installation stops instead of substituting another branch, DKMS, or a `.run` installer.

### PRIME modes

| Mode | Behavior | Considerations |
| --- | --- | --- |
| `on-demand` | Intel renders the desktop; selected applications can use NVIDIA | Recommended default for balanced desktop use and power management |
| `nvidia` | NVIDIA renders the desktop | Usually higher power use; requires a responding NVIDIA driver |
| `intel` | Intel is used and NVIDIA rendering is normally disabled | Useful for power saving or recovery; NVIDIA offload may be unavailable |

Ubuntu's `prime-select` manages `/etc/prime-discrete`, related modprobe configuration, and initramfs updates. The script delegates only after confirmation. It does not edit GRUB, kernel command-line settings, BIOS, or firmware itself. Review `prime-select` output, especially initramfs errors, before rebooting.

### Render offload

For X11 GLX applications, NVIDIA documents:

```bash
__NV_PRIME_RENDER_OFFLOAD=1 \
__GLX_VENDOR_LIBRARY_NAME=nvidia \
application-name
```

For Vulkan or EGL, `__NV_PRIME_RENDER_OFFLOAD=1` is the primary variable. Wayland compositor and application behavior can differ from X11; verify the renderer selected by the specific application rather than assuming these variables force every Wayland application onto NVIDIA.

## 7. GPU Verification

The check queries:

- `nvidia-smi` communication status and GPU model/PCI address.
- `nvidia`, `nvidia_modeset`, `nvidia_drm`, and `nvidia_uvm` module state.
- Temperature, total/used memory, GPU/memory utilization.
- Power draw, power limit, and default power limit.
- PRIME mode.

Investigation hints include:

- Temperature at or above 85°C.
- Memory use at or above 90%, or used memory exceeding total memory.
- Utilization above 100%.
- Power draw above 110% of a reported power limit.

These thresholds are heuristics, not hardware-failure tests. High utilization or memory use can be normal under load. `N/A` can mean a sensor or capability is unsupported, and optional modules may load only when needed. Compare repeated readings and workload before drawing conclusions.

## 8. Troubleshooting

### `nvidia-smi` is missing

Run `./setup-nvidia.sh --check` and review the utility package hint. Do not install an unrelated branch manually. Confirm the branch reported by:

```bash
ubuntu-drivers devices
```

### `nvidia-smi` fails or reports a driver/library mismatch

Record a report and compare the user-space and kernel-module versions:

```bash
./setup-nvidia.sh --report
modinfo -F version nvidia
cat /proc/driver/nvidia/version
```

Ubuntu notes that a mismatch can occur after packages are upgraded while the older module is still running. If packages were just updated, reboot manually and run `--check` again. The script does not unload or reload modules automatically.

### No devices were found

Check the PCI device and loaded drivers:

```bash
lspci -Dnnk
lsmod | grep -E 'nvidia|nouveau|i915'
```

Do not automatically blacklist Nouveau, edit modprobe files, or rebuild initramfs without confirming the cause. Secure Boot can also prevent unsigned modules from loading; inspect it manually with `mokutil --sb-state` when available.

### Module is missing after a kernel change

Check availability for the running kernel:

```bash
uname -r
modinfo -n nvidia
apt-cache policy 'linux-modules-nvidia-*'
```

Install only the package matching the selected driver branch, module flavor, kernel release, and generic flavor. Do not copy a package name from another kernel or driver branch.

### PRIME query fails or the desktop does not start

Switch to a text console, inspect the logs, and restore the previous confirmed mode. On-Demand is the recovery default for the target laptop:

```bash
sudo prime-select query
sudo ./setup-nvidia.sh --prime on-demand
sudo reboot
```

The reboot command is manual; the script never runs it.

### APT has no candidate or the safety simulation fails

Refresh package indexes manually only if appropriate:

```bash
sudo apt update
```

Then rerun `--check`. A refusal involving removal, upgrade, missing kernel modules, or DKMS is intentional. Do not bypass it with forced APT options. Review the simulated package plan and Ubuntu documentation.

### Telemetry looks unusual

Run the check at idle and under a known workload. Compare repeated values. If power or temperature output differs between summary and machine-readable queries, preserve both outputs for investigation and check for driver updates or known NVML issues. A single unusual value is not proof of a hardware defect.

## 9. Safety Precautions

Before system changes:

- Save work and keep access to a text console or recovery session.
- Review the detected GPU, OS, kernel, current driver, recommended package, and APT simulation.
- Keep the previous PRIME mode and package information from the logs.
- Do not run the script through an untrusted modified copy or modified module directory.

The script does not:

- Modify BIOS or firmware.
- Edit GRUB or kernel command-line parameters.
- Load, unload, blacklist, or replace kernel modules directly.
- Remove, purge, reinstall, or upgrade a working NVIDIA driver.
- Permit APT removals or upgrades during its install action.
- Change PRIME mode without confirmation.
- Reboot automatically.

Package installation and Ubuntu's own `prime-select` can still update system package state, modprobe configuration, and initramfs. Confirmation is required, and no tool can guarantee a graphics stack will remain bootable after every package or kernel change.

## 10. Rollback Instructions

### Roll back a PRIME change

Find the previous mode in `logs/changes.log`, then select it explicitly:

```bash
sudo ./setup-nvidia.sh --prime PREVIOUS_MODE
sudo reboot
```

`PREVIOUS_MODE` must be `nvidia`, `intel`, or `on-demand`. If the graphical desktop is unavailable, use a text console. The script asks for confirmation and does not perform an automatic rollback after a partial failure.

### Roll back a driver installation

There is no automatic package rollback because removing or downgrading driver packages can affect the desktop.

1. Review the before/after package versions in the timestamped log and APT history:

   ```bash
   grep -n 'nvidia' logs/changes.log
   less /var/log/apt/history.log
   ```

2. Generate a current report and identify the previously working Ubuntu package and branch.
3. If necessary, use `sudo ./setup-nvidia.sh --prime intel` to reach an Intel-based session, then reboot manually.
4. Restore the previous Ubuntu-packaged driver only after reviewing APT's proposed plan. Use the exact previous package name, for example `nvidia-driver-PREVIOUS_BRANCH-open`, and its matching prebuilt generic-kernel modules. Do not use wildcard purges, `autoremove`, forced removal, or an NVIDIA `.run` uninstaller.
5. Reboot manually, then verify:

   ```bash
   ./setup-nvidia.sh --check
   prime-select query
   nvidia-smi
   ```

If APT proposes unexpected removals or a different branch, cancel and investigate rather than accepting the rollback plan.

## Validation

Run syntax and static checks:

```bash
bash -n setup-nvidia.sh modules/*.sh
shellcheck setup-nvidia.sh modules/*.sh
```

Run safe functional checks:

```bash
./setup-nvidia.sh --help
./setup-nvidia.sh --check
./setup-nvidia.sh --report
```

ShellCheck is optional and is not installed by this project. Driver installation and real PRIME switching should be tested only with an explicit maintenance window and a recovery plan.

## References

- [Ubuntu: Install NVIDIA drivers](https://ubuntu.com/os/docs/latest/how-to/graphical-interface/gpu-drivers/install-nvidia-drivers)
- [Ubuntu: Troubleshoot NVIDIA GPU and drivers](https://ubuntu.com/os/docs/latest/how-to/graphical-interface/gpu-drivers/troubleshoot-nvidia/)
- [NVIDIA 620.73.04: Open Linux Kernel Modules](https://download.nvidia.com/XFree86/Linux-x86_64/620.73.04/README/kernel_open.html)
- [NVIDIA 620.73.04: PRIME Render Offload](https://download.nvidia.com/XFree86/Linux-x86_64/620.73.04/README/primerenderoffload.html)
- [NVIDIA System Management Interface](https://developer.nvidia.com/system-management-interface)
