# shellcheck shell=bash
# NVIDIA driver inspection and guarded installation. Sourced by setup-nvidia.sh.

MISSING_NVIDIA_UTILITIES=()

package_is_installed() {
    local package_name="$1"
    local status=""

    if ! status="$(dpkg-query -W -f='${db:Status-Abbrev}' "$package_name" 2>/dev/null)"; then
        return 1
    fi
    [[ "$status" == ii* ]]
}

detect_driver_details() {
    local version_output=""
    local first_line=""
    local license=""

    NVIDIA_DRIVER_VERSION="unknown"
    NVIDIA_MODULE_VERSION="unknown"
    NVIDIA_DRIVER_FLAVOR="unknown"

    if command_exists nvidia-smi; then
        if version_output="$(nvidia-smi --query-gpu=driver_version --format=csv,noheader 2>/dev/null)"; then
            NVIDIA_DRIVER_VERSION="${version_output%%$'\n'*}"
        fi
    fi

    if version_output="$(modinfo -F version nvidia 2>/dev/null)"; then
        NVIDIA_MODULE_VERSION="$version_output"
        if [[ "$NVIDIA_DRIVER_VERSION" == "unknown" ]]; then
            NVIDIA_DRIVER_VERSION="$version_output"
        fi
    fi

    if license="$(modinfo -F license nvidia 2>/dev/null)"; then
        if [[ "$license" == "Dual MIT/GPL" ]]; then
            NVIDIA_DRIVER_FLAVOR="open"
        elif [[ "$license" == "NVIDIA" ]]; then
            NVIDIA_DRIVER_FLAVOR="proprietary"
        fi
    fi

    if [[ -r /proc/driver/nvidia/version ]]; then
        if IFS= read -r first_line < /proc/driver/nvidia/version; then
            if [[ "$first_line" == *"Open Kernel Module"* ]]; then
                NVIDIA_DRIVER_FLAVOR="open"
            elif [[ "$first_line" == *"Kernel Module"* && "$NVIDIA_DRIVER_FLAVOR" == "unknown" ]]; then
                NVIDIA_DRIVER_FLAVOR="proprietary"
            fi
        fi
    fi
}

check_nvidia_utilities() {
    local -a commands=(nvidia-smi nvidia-settings prime-select ubuntu-drivers)
    local -a packages=(nvidia-utils-BRANCH nvidia-settings nvidia-prime ubuntu-drivers-common)
    local i=0

    MISSING_NVIDIA_UTILITIES=()
    for i in "${!commands[@]}"; do
        if ! command_exists "${commands[$i]}"; then
            MISSING_NVIDIA_UTILITIES+=("${commands[$i]}")
            warn "Utility '${commands[$i]}' is missing (package hint: ${packages[$i]})."
        fi
    done

    if (( ${#MISSING_NVIDIA_UTILITIES[@]} == 0 )); then
        printf '%s\n' "  NVIDIA and Ubuntu management utilities are present."
    fi
}

check_nvidia_driver() {
    local smi_output=""

    section "NVIDIA driver"
    detect_driver_details
    check_nvidia_utilities

    printf '  Reported driver version: %s\n' "$NVIDIA_DRIVER_VERSION"
    printf '  Kernel module version:   %s\n' "$NVIDIA_MODULE_VERSION"
    printf '  Kernel module flavor:    %s\n' "$NVIDIA_DRIVER_FLAVOR"
    printf '  Running kernel:          %s\n' "$(uname -r)"

    NVIDIA_DRIVER_WORKING=0
    if command_exists nvidia-smi; then
        if smi_output="$(nvidia-smi 2>&1)"; then
            NVIDIA_DRIVER_WORKING=1
            success "nvidia-smi can communicate with the NVIDIA driver."
        else
            warn "nvidia-smi failed: ${smi_output%%$'\n'*}"
        fi
    fi

    if module_loaded nvidia; then
        printf '%s\n' "  NVIDIA kernel module is loaded."
    else
        warn "NVIDIA kernel module is not loaded."
    fi

    if (( NVIDIA_DRIVER_WORKING == 0 )); then
        warn "The driver is not confirmed as working. No automatic repair or reload will be attempted."
    fi
}

check_recommended_driver() {
    local package_name=""
    local policy_output=""

    RECOMMENDED_DRIVER_PACKAGE=""
    RECOMMENDED_DRIVER_CANDIDATE=""
    RECOMMENDED_DRIVER_AVAILABLE=0
    UBUNTU_DRIVERS_OUTPUT=""

    section "Ubuntu driver recommendation"
    if ! command_exists ubuntu-drivers; then
        warn "ubuntu-drivers is unavailable; the recommended package cannot be detected."
        return 0
    fi

    if ! UBUNTU_DRIVERS_OUTPUT="$(ubuntu-drivers devices 2>&1)"; then
        warn "ubuntu-drivers devices failed: ${UBUNTU_DRIVERS_OUTPUT}"
        return 0
    fi

    package_name="$(awk -F: '
        $1 ~ /^driver[[:space:]]*$/ && $0 ~ /recommended/ {
            value = $2
            gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
            split(value, fields, /[[:space:]]+/)
            print fields[1]
            exit
        }
    ' <<< "$UBUNTU_DRIVERS_OUTPUT")"

    if [[ ! "$package_name" =~ ^nvidia-driver-[0-9]+(-[a-z0-9]+)*$ ]]; then
        warn "No usable NVIDIA package marked 'recommended' was found in ubuntu-drivers output."
        return 0
    fi

    RECOMMENDED_DRIVER_PACKAGE="$package_name"
    printf '  Recommended package: %s\n' "$RECOMMENDED_DRIVER_PACKAGE"

    if ! command_exists apt-cache; then
        warn "apt-cache is unavailable; package candidate availability cannot be checked."
        return 0
    fi

    if ! policy_output="$(apt-cache policy "$RECOMMENDED_DRIVER_PACKAGE" 2>&1)"; then
        warn "apt-cache could not inspect '${RECOMMENDED_DRIVER_PACKAGE}': ${policy_output}"
        return 0
    fi

    RECOMMENDED_DRIVER_CANDIDATE="$(awk '/Candidate:/ { print $2; exit }' <<< "$policy_output")"
    if [[ -n "$RECOMMENDED_DRIVER_CANDIDATE" && "$RECOMMENDED_DRIVER_CANDIDATE" != "(none)" ]]; then
        RECOMMENDED_DRIVER_AVAILABLE=1
        printf '  APT candidate:         %s\n' "$RECOMMENDED_DRIVER_CANDIDATE"
    else
        warn "The recommended package has no APT candidate. Refresh package indexes manually if needed."
    fi

    if package_is_installed "$RECOMMENDED_DRIVER_PACKAGE"; then
        printf '%s\n' "  Recommended package is installed."
    else
        printf '%s\n' "  Recommended package is not installed."
    fi
}

print_ubuntu_drivers_output() {
    local line=""

    section "Available drivers reported by Ubuntu"
    if [[ -z "$UBUNTU_DRIVERS_OUTPUT" ]]; then
        printf '%s\n' "  No ubuntu-drivers output is available."
        return 0
    fi

    while IFS= read -r line; do
        printf '  %s\n' "$line"
    done <<< "$UBUNTU_DRIVERS_OUTPUT"
}

print_installed_nvidia_packages() {
    local package_data=""

    section "Installed NVIDIA-related packages"
    if ! package_data="$(dpkg-query -W \
        -f='${binary:Package}\t${Version}\t${db:Status-Abbrev}\n' 'nvidia-*' 2>/dev/null)"; then
        printf '%s\n' "  No matching package information was returned."
        return 0
    fi

    if [[ -z "$package_data" ]]; then
        printf '%s\n' "  No NVIDIA-related packages were found."
        return 0
    fi

    awk -F '\t' '$3 ~ /^ii/ { printf "  %-42s %s\n", $1, $2 }' <<< "$package_data"
}

require_apt_package_available() {
    local package_name="$1"
    local policy_output=""
    local candidate=""

    if ! policy_output="$(apt-cache policy "$package_name" 2>&1)"; then
        die "apt-cache could not inspect required package '${package_name}'. No packages were changed."
    fi

    candidate="$(awk '/Candidate:/ { print $2; exit }' <<< "$policy_output")"
    if [[ -z "$candidate" || "$candidate" == "(none)" ]]; then
        die "Required package '${package_name}' has no APT candidate. Refresh indexes manually if appropriate; no packages were changed."
    fi

    printf '  Available: %-62s %s\n' "$package_name" "$candidate"
}

install_recommended_driver() {
    local simulation_output=""
    local previous_version=""
    local branch_flavor=""
    local kernel_release=""
    local module_meta_package=""
    local running_module_package=""
    local package_list=""
    local current_prime_mode=""

    require_root
    require_supported_system
    require_command ubuntu-drivers ubuntu-drivers-common
    require_command apt-cache apt
    require_command apt-get apt

    detect_gpus
    check_nvidia_driver
    check_recommended_driver

    if (( NVIDIA_GPU_DETECTED == 0 )); then
        die "No NVIDIA GPU was detected. Driver installation was not attempted."
    fi

    if (( NVIDIA_DRIVER_WORKING == 1 )); then
        success "A working NVIDIA driver (${NVIDIA_DRIVER_VERSION}) is already present. Installation is unnecessary and was skipped."
        return 0
    fi

    if [[ -z "$RECOMMENDED_DRIVER_PACKAGE" ]]; then
        die "Ubuntu did not provide a usable recommended NVIDIA package. No packages were changed."
    fi
    if (( RECOMMENDED_DRIVER_AVAILABLE == 0 )); then
        die "The recommended package is unavailable from current APT indexes. Run 'sudo apt update' manually if appropriate, then retry."
    fi

    if package_is_installed "$RECOMMENDED_DRIVER_PACKAGE"; then
        die "The recommended package is installed but not working. Automatic reinstall, removal, and module reload are intentionally disabled; see README troubleshooting."
    fi

    # Explicit prebuilt packages avoid an implicit DKMS fallback and match the running generic kernel.
    kernel_release="$(uname -r)"
    branch_flavor="${RECOMMENDED_DRIVER_PACKAGE#nvidia-driver-}"
    module_meta_package="linux-modules-nvidia-${branch_flavor}-generic"
    running_module_package="linux-modules-nvidia-${branch_flavor}-${kernel_release}"

    section "Prebuilt kernel module availability"
    require_apt_package_available "$module_meta_package"
    require_apt_package_available "$running_module_package"

    local -a install_packages=(
        "$module_meta_package"
        "$running_module_package"
        "$RECOMMENDED_DRIVER_PACKAGE"
    )
    printf -v package_list '%s ' "${install_packages[@]}"
    package_list="${package_list% }"

    previous_version="$NVIDIA_DRIVER_VERSION"
    section "Driver installation safety check"
    warn "Requested packages: ${package_list}"
    warn "Driver candidate: ${RECOMMENDED_DRIVER_CANDIDATE}"
    warn "APT may install new dependencies. Package removals and upgrades are forbidden by --no-remove --no-upgrade."
    warn "The script does not update APT indexes, invoke ubuntu-drivers install, or use NVIDIA .run installers."

    # Simulation exposes dependency or conflict problems before the user confirms changes.
    if ! simulation_output="$(apt-get --simulate --no-remove --no-upgrade \
        install "${install_packages[@]}" 2>&1)"; then
        printf '%s\n' "$simulation_output" >&2
        die "APT simulation failed safely. No packages were changed."
    fi
    printf '%s\n' "$simulation_output"

    # Refuse unsafe plans even if APT behavior changes in a future release.
    if awk '$1 == "Remv" { found=1 } END { exit !found }' <<< "$simulation_output"; then
        die "APT planned a package removal. Installation was refused before any change."
    fi
    if awk '$1 == "Inst" && $3 ~ /^\[/ { found=1 } END { exit !found }' <<< "$simulation_output"; then
        die "APT planned a package upgrade. Installation was refused before any change."
    fi
    if awk '$1 == "Inst" && $2 ~ /^nvidia-dkms-/ { found=1 } END { exit !found }' <<< "$simulation_output"; then
        die "APT planned a DKMS fallback instead of using only prebuilt modules. Installation was refused."
    fi
    if ! awk -v package="$RECOMMENDED_DRIVER_PACKAGE" \
        '$1 == "Inst" && $2 == package { found=1 } END { exit !found }' <<< "$simulation_output"; then
        die "APT did not plan to install the recommended driver. No packages were changed."
    fi

    if ! confirm_action "Install Ubuntu's recommended driver and prebuilt modules (${package_list})?"; then
        info "Cancelled. No packages were installed."
        return 0
    fi

    if ! apt-get --no-remove --no-upgrade install "${install_packages[@]}"; then
        error "APT installation failed. Review the output above and /var/log/apt/history.log."
        error "No automatic package removal or rollback will be attempted."
        return 1
    fi

    record_change "Installed packages '${package_list}'; driver candidate '${RECOMMENDED_DRIVER_CANDIDATE}'; previous driver '${previous_version}'; reboot required"
    success "APT completed the recommended driver installation."
    warn "Reboot manually before verification so the running kernel and user-space driver can synchronize."

    check_nvidia_driver
    verify_gpu
}
