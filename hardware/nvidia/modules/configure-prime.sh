# shellcheck shell=bash
# PRIME mode inspection and confirmed configuration. Sourced by setup-nvidia.sh.

get_prime_mode() {
    local mode=""

    if ! command_exists prime-select; then
        return 1
    fi
    if ! mode="$(prime-select query 2>/dev/null)"; then
        return 1
    fi

    printf '%s\n' "$mode"
}

print_prime_explanation() {
    local mode="$1"

    case "$mode" in
        nvidia)
            printf '%s\n' "NVIDIA mode renders the desktop on the dedicated GPU and usually uses more power."
            ;;
        intel)
            printf '%s\n' "Intel mode uses the integrated GPU and normally disables NVIDIA rendering until another mode is selected."
            ;;
        on-demand)
            printf '%s\n' "On-Demand uses Intel for the desktop and allows selected applications to use NVIDIA render offload."
            ;;
    esac
}

configure_prime() {
    local requested_mode="$1"
    local current_mode=""
    local verified_mode=""

    case "$requested_mode" in
        nvidia|intel|on-demand)
            ;;
        *)
            die "Invalid PRIME mode '${requested_mode}'. Use nvidia, intel, or on-demand." 2
            ;;
    esac

    require_root
    require_supported_system
    require_command prime-select nvidia-prime
    detect_gpus

    if (( NVIDIA_GPU_DETECTED == 0 )); then
        die "No NVIDIA GPU was detected. PRIME configuration was not changed."
    fi

    check_nvidia_driver
    if ! current_mode="$(get_prime_mode)"; then
        die "Unable to query the current PRIME mode. No configuration was changed."
    fi

    if [[ "$requested_mode" != "intel" ]] && (( NVIDIA_DRIVER_WORKING == 0 )); then
        if [[ "$current_mode" == "intel" && "$NVIDIA_MODULE_VERSION" != "unknown" ]]; then
            warn "NVIDIA is disabled by Intel mode, but module version ${NVIDIA_MODULE_VERSION} is installed. A confirmed mode change can re-enable it after reboot."
        else
            die "The NVIDIA driver is not responding. Repair it before selecting '${requested_mode}'; no mode was changed."
        fi
    fi

    section "PRIME configuration"
    info "Current mode: ${current_mode}"
    info "Requested mode: ${requested_mode} (default: on-demand)"
    print_prime_explanation "$requested_mode"

    if [[ "$current_mode" == "$requested_mode" ]]; then
        success "PRIME is already set to '${requested_mode}'. No change or reboot is needed."
        return 0
    fi

    warn "Changing PRIME mode affects the next graphics session and requires a reboot."
    warn "Ubuntu's prime-select may update PRIME/modprobe configuration and rebuild initramfs."
    warn "This script does not edit GRUB or kernel command-line settings and will not reboot automatically."

    if ! confirm_action "Change PRIME mode from '${current_mode}' to '${requested_mode}'?"; then
        info "Cancelled. PRIME mode remains '${current_mode}'."
        return 0
    fi

    if ! prime-select "$requested_mode"; then
        error "prime-select failed. Check its output and initramfs messages above."
        error "If a partial change occurred, restore the previous mode manually with:"
        error "sudo '${SCRIPT_DIR}/setup-nvidia.sh' --prime ${current_mode}"
        return 1
    fi

    record_change "PRIME mode changed from '${current_mode}' to '${requested_mode}'; reboot required"

    if ! verified_mode="$(get_prime_mode)"; then
        die "The mode was changed, but verification failed. Review PRIME configuration before rebooting."
    fi
    if [[ "$verified_mode" != "$requested_mode" ]]; then
        die "Verification expected '${requested_mode}' but found '${verified_mode}'. Review configuration before rebooting."
    fi

    success "PRIME mode is now configured as '${verified_mode}'."
    warn "Reboot manually to apply the mode fully. Run './setup-nvidia.sh --check' afterward."
}
