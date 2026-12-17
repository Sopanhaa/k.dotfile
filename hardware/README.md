# Hardware

## Overview

This directory organizes hardware-specific documentation and future configuration for the target laptop. The supplied specifications are recorded in the [hardware baseline](../system/hardware.md).

No hardware settings have been applied or included.

## Areas

| Directory | Planned content |
| --- | --- |
| `nvidia/` | Verified NVIDIA driver and GPU configuration notes |
| `graphics/` | Graphics stack and display behavior |
| `audio/` | Detected audio devices and configuration |
| `power-management/` | Verified power, suspend, and battery settings |

## Installation and configuration

Do not add driver, kernel, firmware, or boot changes without first confirming the hardware and consulting official documentation. Future changes must include verification and rollback notes.

## Verification

- [ ] Confirm the hardware baseline.
- [ ] Record driver and firmware details only after inspecting the target system.
- [ ] Test graphics, audio, and power behavior before documenting them as working.

## Troubleshooting

Use the [troubleshooting guide](../docs/troubleshooting.md) for confirmed issues, resolutions, and rollback steps.

## References

- [NVIDIA documentation](https://docs.nvidia.com/)
- [Ubuntu documentation](https://documentation.ubuntu.com/)
- [MSI](https://www.msi.com/)
