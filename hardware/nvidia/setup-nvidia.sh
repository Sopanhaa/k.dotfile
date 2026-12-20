#!/usr/bin/env bash
# Safely inspect and configure NVIDIA graphics on Kubuntu.
# Read-only modes never change system configuration. Local logs are still written.

set -Eeuo pipefail
IFS=$'\n\t'
umask 022

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
readonly SCRIPT_DIR
readonly MODULES_DIR="${SCRIPT_DIR}/modules"
readonly LOG_DIR="${SCRIPT_DIR}/logs"
readonly REPORT_DIR="${SCRIPT_DIR}/reports"
readonly RUN_ID="$(date +%Y%m%d-%H%M%S)-$$"
readonly LOG_FILE="${LOG_DIR}/nvidia-setup-${RUN_ID}.log"
readonly CHANGE_LOG="${LOG_DIR}/changes.log"

ACTION="check"
ACTION_WAS_SET=0
PRIME_MODE="on-demand"
OUTPUT_OWNER=""

# Shared state populated by the modules.
NVIDIA_GPU_DETECTED=0
INTEL_GPU_DETECTED=0
NVIDIA_DRIVER_VERSION="unknown"
NVIDIA_MODULE_VERSION="unknown"
NVIDIA_DRIVER_FLAVOR="unknown"
NVIDIA_DRIVER_WORKING=0
RECOMMENDED_DRIVER_PACKAGE=""
RECOMMENDED_DRIVER_CANDIDATE=""
RECOMMENDED_DRIVER_AVAILABLE=0
UBUNTU_DRIVERS_OUTPUT=""

info() {
    printf '[INFO] %s\n' "$*"
}

success() {
    printf '[OK] %s\n' "$*"
}

warn() {
    printf '[WARN] %s\n' "$*" >&2
}

error() {
    printf '[ERROR] %s\n' "$*" >&2
}

section() {
    printf '\n== %s ==\n' "$1"
}

die() {
    local message="$1"
    local status="${2:-1}"
    error "$message"
    exit "$status"
}

handle_error() {
    local status=$?
    trap - ERR
    printf '\n[ERROR] Command failed at line %s (exit %s): %s\n' \
        "${BASH_LINENO[0]:-unknown}" "$status" "$BASH_COMMAND" >&2
    printf '[ERROR] Stopped immediately; no automatic rollback was attempted.\n' >&2
    exit "$status"
}
trap handle_error ERR

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

require_command() {
    local command_name="$1"
    local package_name="$2"

    if ! command_exists "$command_name"; then
        die "Required command '${command_name}' is missing. Install package '${package_name}' manually."
    fi
}

require_root() {
    if (( EUID != 0 )); then
        die "This action requires root. Re-run it with sudo; checks and reports do not need sudo."
    fi
}

require_supported_system() {
    local ID=""
    local VERSION_ID=""
    local PRETTY_NAME=""
    local kernel_release=""

    if [[ ! -r /etc/os-release ]]; then
        die "Cannot verify the operating system. System-changing actions are disabled."
    fi

    # Kubuntu uses ID=ubuntu in /etc/os-release.
    # shellcheck source=/dev/null
    source /etc/os-release
    kernel_release="$(uname -r)"

    if [[ "$ID" != "ubuntu" || "$VERSION_ID" != "26.04" ]]; then
        die "Unsupported system '${PRETTY_NAME:-unknown}'. Changes are supported only on Kubuntu/Ubuntu 26.04 LTS."
    fi
    if [[ ! "$kernel_release" =~ ^[0-9]+\.[0-9]+\.[0-9]+-[0-9]+-generic$ ]]; then
        die "Unsupported kernel '${kernel_release}'. Changes are supported only on an Ubuntu generic kernel."
    fi

    info "Compatibility check: ${PRETTY_NAME}, generic kernel ${kernel_release}"
}

confirm_action() {
    local prompt="$1"
    local reply=""

    if ! read -r -p "${prompt} [y/N] " reply; then
        printf '\n'
        return 1
    fi

    [[ "$reply" == "y" || "$reply" == "Y" || "$reply" == "yes" || "$reply" == "YES" ]]
}

record_change() {
    local message="$1"

    if [[ ! -e "$CHANGE_LOG" ]]; then
        touch "$CHANGE_LOG"
        apply_output_ownership "$CHANGE_LOG"
    fi
    printf '%s %s\n' "$(date --iso-8601=seconds)" "$message" >> "$CHANGE_LOG"
}

apply_output_ownership() {
    if [[ -n "$OUTPUT_OWNER" ]]; then
        chown -- "$OUTPUT_OWNER" "$@"
    fi
}

prepare_output() {
    mkdir -p -- "$LOG_DIR" "$REPORT_DIR"

    # sudo should not leave new repository output owned by root.
    if (( EUID == 0 )) && [[ -n "${SUDO_USER:-}" && "${SUDO_USER}" != "root" ]]; then
        if id -- "$SUDO_USER" >/dev/null 2>&1; then
            OUTPUT_OWNER="${SUDO_USER}:$(id -gn -- "$SUDO_USER")"
        fi
    fi

    apply_output_ownership "$LOG_DIR" "$REPORT_DIR"
    touch "$LOG_FILE"
    apply_output_ownership "$LOG_FILE"

    # Keep a complete timestamped transcript, including errors.
    exec > >(tee -a "$LOG_FILE") 2>&1
    info "Log file: ${LOG_FILE}"
    info "Run started: $(date --iso-8601=seconds)"
    info "Kernel: $(uname -r)"
}

check_base_dependencies() {
    require_command awk gawk
    require_command chown coreutils
    require_command date coreutils
    require_command mkdir coreutils
    require_command tee coreutils
    require_command touch coreutils
    require_command uname coreutils
    require_command lspci pciutils
    require_command modinfo kmod
    require_command dpkg-query dpkg
}

print_help() {
    cat <<'EOF'
NVIDIA setup and diagnostics for Kubuntu 26.04 LTS

Usage:
  ./setup-nvidia.sh                 Read-only hardware and driver checks (default)
  ./setup-nvidia.sh --check         Same read-only checks
  ./setup-nvidia.sh --report        Generate a timestamped diagnostic report
  sudo ./setup-nvidia.sh --prime [MODE]
                                    Select nvidia, intel, or on-demand PRIME mode
                                    MODE defaults to on-demand; confirmation is required
  sudo ./setup-nvidia.sh --install-driver
                                    Install Ubuntu's recommended driver after confirmation
  ./setup-nvidia.sh --help          Display this help

Only one action can be used per invocation. Checks and reports do not change system
configuration, but they create local log/report files. Driver installation does not
update APT indexes, upgrade packages, remove packages, or reinstall a working driver.
The script never reboots the system and never edits BIOS, firmware, GRUB, or kernel
command-line settings.

Logs:    hardware/nvidia/logs/
Reports: hardware/nvidia/reports/
EOF
}

set_action() {
    local requested_action="$1"

    if (( ACTION_WAS_SET == 1 )) && [[ "$ACTION" != "$requested_action" ]]; then
        die "Only one action may be used per invocation. Use --help for usage." 2
    fi
    ACTION="$requested_action"
    ACTION_WAS_SET=1
}

parse_arguments() {
    while (( $# > 0 )); do
        case "$1" in
            --help|-h)
                set_action help
                shift
                ;;
            --check)
                set_action check
                shift
                ;;
            --report)
                set_action report
                shift
                ;;
            --install-driver)
                set_action install-driver
                shift
                ;;
            --prime)
                set_action prime
                shift
                if (( $# > 0 )) && [[ "$1" != --* ]]; then
                    PRIME_MODE="$1"
                    shift
                fi
                ;;
            --prime=*)
                set_action prime
                PRIME_MODE="${1#*=}"
                shift
                ;;
            --)
                shift
                if (( $# > 0 )); then
                    die "Unexpected positional arguments. Use --help for usage." 2
                fi
                ;;
            *)
                die "Unknown argument '$1'. Use --help for usage." 2
                ;;
        esac
    done
}

run_check() {
    detect_gpus
    check_nvidia_driver
    check_recommended_driver
    verify_gpu
    success "Inspection complete. No system configuration was changed."
}

# shellcheck source=modules/detect-gpu.sh
source "${MODULES_DIR}/detect-gpu.sh"
# shellcheck source=modules/check-driver.sh
source "${MODULES_DIR}/check-driver.sh"
# shellcheck source=modules/configure-prime.sh
source "${MODULES_DIR}/configure-prime.sh"
# shellcheck source=modules/verify-gpu.sh
source "${MODULES_DIR}/verify-gpu.sh"
# shellcheck source=modules/generate-report.sh
source "${MODULES_DIR}/generate-report.sh"

main() {
    parse_arguments "$@"

    if [[ "$ACTION" == "help" ]]; then
        print_help
        return 0
    fi

    check_base_dependencies
    prepare_output

    case "$ACTION" in
        check)
            run_check
            ;;
        report)
            generate_report
            ;;
        prime)
            configure_prime "$PRIME_MODE"
            ;;
        install-driver)
            install_recommended_driver
            ;;
        *)
            die "Internal error: unsupported action '${ACTION}'."
            ;;
    esac

    info "Run finished: $(date --iso-8601=seconds)"
    info "Log saved to: ${LOG_FILE}"
}

# Allow isolated tests to source functions without executing the CLI.
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi
