# shellcheck shell=bash
# Timestamped, non-sensitive diagnostic reports. Sourced by setup-nvidia.sh.

print_system_details() {
    local pretty_name="unknown"
    local product_name="unknown"

    section "System"
    if [[ -r /etc/os-release ]]; then
        # shellcheck source=/dev/null
        source /etc/os-release
        pretty_name="${PRETTY_NAME:-unknown}"
    fi
    if [[ -r /sys/class/dmi/id/product_name ]]; then
        IFS= read -r product_name < /sys/class/dmi/id/product_name || true
    fi

    printf '  Timestamp:       %s\n' "$(date --iso-8601=seconds)"
    printf '  OS:              %s\n' "$pretty_name"
    printf '  Product:         %s\n' "$product_name"
    printf '  Kernel:          %s\n' "$(uname -r)"
    printf '  Kernel release:  %s\n' "$(uname -v)"
    printf '  Desktop:         %s\n' "${XDG_CURRENT_DESKTOP:-unknown}"
    printf '  Session type:    %s\n' "${XDG_SESSION_TYPE:-unknown}"
    printf '%s\n' "  Serial numbers, GPU UUIDs, and process lists are intentionally excluded."
}

generate_report_content() {
    print_system_details
    detect_gpus
    check_nvidia_driver
    check_recommended_driver
    print_ubuntu_drivers_output
    print_installed_nvidia_packages
    verify_gpu
}

generate_report() {
    local report_file="${REPORT_DIR}/nvidia-report-${RUN_ID}.txt"

    if [[ -e "$report_file" ]]; then
        die "Refusing to overwrite an existing report: ${report_file}"
    fi

    touch "$report_file"
    apply_output_ownership "$report_file"

    section "Diagnostic report"
    info "Writing report: ${report_file}"

    # tee writes the report while the main logger keeps the same transcript.
    generate_report_content 2>&1 | tee "$report_file"

    success "Diagnostic report saved to: ${report_file}"
    info "Review the report before sharing it with another person or support service."
}
