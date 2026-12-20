# shellcheck shell=bash
# GPU and kernel-module detection. This file is sourced by setup-nvidia.sh.

DISPLAY_DEVICES=()

module_loaded() {
    local module_name="${1//-/_}"
    [[ -d "/sys/module/${module_name}" ]]
}

print_kernel_module() {
    local module_name="$1"
    local loaded="no"
    local module_path="not found for the running kernel"
    local detected_path=""

    if module_loaded "$module_name"; then
        loaded="yes"
    fi

    if detected_path="$(modinfo -n "$module_name" 2>/dev/null)"; then
        module_path="$detected_path"
    fi

    printf '  %-16s loaded: %-3s available: %s\n' \
        "$module_name" "$loaded" "$module_path"
}

detect_gpus() {
    local lspci_output=""
    local line=""
    local address=""
    local details=""
    local detail_line=""

    DISPLAY_DEVICES=()
    NVIDIA_GPU_DETECTED=0
    INTEL_GPU_DETECTED=0

    section "Display hardware"
    if ! lspci_output="$(lspci -Dnn 2>&1)"; then
        warn "lspci failed: ${lspci_output}"
        return 1
    fi

    while IFS= read -r line; do
        if [[ "$line" != *"VGA compatible controller"* &&
              "$line" != *"3D controller"* &&
              "$line" != *"Display controller"* ]]; then
            continue
        fi

        DISPLAY_DEVICES+=("$line")
        address="${line%% *}"
        printf '  %s\n' "$line"

        if details="$(lspci -Dnnk -s "$address" 2>/dev/null)"; then
            while IFS= read -r detail_line; do
                case "$detail_line" in
                    *"Kernel driver in use:"*|*"Kernel modules:"*)
                        printf '    %s\n' "${detail_line#"${detail_line%%[![:space:]]*}"}"
                        ;;
                esac
            done <<< "$details"
        fi

        if [[ "$line" == *"NVIDIA Corporation"* || "$line" == *"[10de:"* ]]; then
            NVIDIA_GPU_DETECTED=1
        elif [[ "$line" == *"Intel Corporation"* || "$line" == *"[8086:"* ]]; then
            INTEL_GPU_DETECTED=1
        fi
    done <<< "$lspci_output"

    if (( ${#DISPLAY_DEVICES[@]} == 0 )); then
        warn "No VGA, 3D, or display controllers were detected."
    fi
    if (( NVIDIA_GPU_DETECTED == 0 )); then
        warn "No NVIDIA display device was detected."
    fi
    if (( INTEL_GPU_DETECTED == 0 )); then
        warn "No Intel integrated display device was detected."
    fi

    section "Kernel module availability"
    printf '%s\n' "Module paths are queried for the running kernel; no modules are loaded by this check."
    local module_name=""
    for module_name in i915 nvidia nvidia_modeset nvidia_drm nvidia_uvm nouveau; do
        print_kernel_module "$module_name"
    done
}
