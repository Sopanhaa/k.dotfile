# shellcheck shell=bash
# Read-only NVIDIA telemetry and sanity checks. Sourced by setup-nvidia.sh.

is_nonnegative_number() {
    [[ "$1" =~ ^[0-9]+([.][0-9]+)?$ ]]
}

trim_whitespace() {
    local value="$1"
    value="${value#"${value%%[![:space:]]*}"}"
    value="${value%"${value##*[![:space:]]}"}"
    printf '%s' "$value"
}

number_at_least() {
    local value="$1"
    local threshold="$2"
    awk -v value="$value" -v threshold="$threshold" 'BEGIN { exit !(value >= threshold) }'
}

number_greater_than() {
    local value="$1"
    local threshold="$2"
    awk -v value="$value" -v threshold="$threshold" 'BEGIN { exit !(value > threshold) }'
}

number_at_most() {
    local value="$1"
    local threshold="$2"
    awk -v value="$value" -v threshold="$threshold" 'BEGIN { exit !(value <= threshold) }'
}

flag_unusual_readings() {
    local temperature="$1"
    local memory_total="$2"
    local memory_used="$3"
    local gpu_utilization="$4"
    local power_draw="$5"
    local power_limit="$6"
    local power_default_limit="$7"
    local usable_limit=""

    # These are investigation hints, not hardware-failure diagnoses.
    if is_nonnegative_number "$temperature"; then
        if number_at_least "$temperature" 85; then
            warn "Temperature ${temperature} C is high for this heuristic check. Investigate workload and cooling if unexpected."
        elif number_at_most "$temperature" 0; then
            warn "Temperature '${temperature}' is not a plausible positive sensor reading; investigate the sensor report."
        fi
    fi

    if is_nonnegative_number "$memory_total" && is_nonnegative_number "$memory_used"; then
        if number_greater_than "$memory_used" "$memory_total"; then
            warn "Used memory exceeds reported total memory. Recheck driver/NVML readings."
        elif number_greater_than "$memory_total" 0 && \
             number_at_least "$memory_used" "$(awk -v total="$memory_total" 'BEGIN { print total * 0.90 }')"; then
            warn "GPU memory use is at least 90% of reported total. This can be normal under load."
        fi
    fi

    if is_nonnegative_number "$gpu_utilization"; then
        if number_greater_than "$gpu_utilization" 100; then
            warn "GPU utilization exceeds 100%; recheck the NVML reading."
        elif number_at_least "$gpu_utilization" 95; then
            info "GPU utilization is at least 95% at this sample instant; this can be normal under load."
        fi
    fi

    if is_nonnegative_number "$power_limit" && number_greater_than "$power_limit" 0; then
        usable_limit="$power_limit"
    elif is_nonnegative_number "$power_default_limit" && number_greater_than "$power_default_limit" 0; then
        usable_limit="$power_default_limit"
    fi

    if [[ -n "$usable_limit" ]] && is_nonnegative_number "$power_draw"; then
        if number_greater_than "$power_draw" "$(awk -v limit="$usable_limit" 'BEGIN { print limit * 1.10 }')"; then
            warn "Power draw ${power_draw} W exceeds 110% of the reported ${usable_limit} W limit. Recheck the reading and driver telemetry."
        fi
    fi
}

verify_gpu_row() {
    local row="$1"
    local -a fields=()
    local index="" bus_id="" driver_version="" temperature=""
    local memory_total="" memory_used="" gpu_utilization="" memory_utilization=""
    local power_draw="" power_limit="" power_default_limit=""
    local i=0

    IFS=',' read -r -a fields <<< "$row"
    if (( ${#fields[@]} != 11 )); then
        warn "Unexpected nvidia-smi query row: ${row}"
        return 0
    fi

    for i in "${!fields[@]}"; do
        fields[$i]="$(trim_whitespace "${fields[$i]}")"
    done

    index="${fields[0]}"
    bus_id="${fields[1]}"
    driver_version="${fields[2]}"
    temperature="${fields[3]}"
    memory_total="${fields[4]}"
    memory_used="${fields[5]}"
    gpu_utilization="${fields[6]}"
    memory_utilization="${fields[7]}"
    power_draw="${fields[8]}"
    power_limit="${fields[9]}"
    power_default_limit="${fields[10]}"

    printf '\n  GPU %s at %s\n' "$index" "$bus_id"
    printf '    Driver:             %s\n' "$driver_version"
    printf '    Temperature:        %s C\n' "$temperature"
    printf '    Memory used/total:  %s / %s MiB\n' "$memory_used" "$memory_total"
    printf '    GPU utilization:    %s %%\n' "$gpu_utilization"
    printf '    Memory utilization: %s %%\n' "$memory_utilization"
    printf '    Power draw:         %s W\n' "$power_draw"
    printf '    Power limit:        %s W\n' "$power_limit"
    printf '    Default power cap:  %s W\n' "$power_default_limit"

    flag_unusual_readings "$temperature" "$memory_total" "$memory_used" \
        "$gpu_utilization" "$power_draw" "$power_limit" "$power_default_limit"
}

verify_gpu() {
    local module_name=""
    local mode=""
    local gpu_list=""
    local metrics=""
    local row=""

    section "NVIDIA GPU verification"
    for module_name in nvidia nvidia_modeset nvidia_drm nvidia_uvm; do
        if module_loaded "$module_name"; then
            printf '  Module %-16s loaded\n' "$module_name"
        elif [[ "$module_name" == "nvidia" ]]; then
            warn "Required kernel module 'nvidia' is not loaded."
        else
            info "Module '${module_name}' is not currently loaded; it may load only when needed."
        fi
    done

    if ! command_exists nvidia-smi; then
        warn "nvidia-smi is unavailable; GPU telemetry cannot be checked."
    else
        if gpu_list="$(nvidia-smi --query-gpu=index,name,pci.bus_id --format=csv,noheader 2>&1)"; then
            printf '\n%s\n' "$gpu_list"
        else
            warn "nvidia-smi could not list GPUs: ${gpu_list}"
        fi

        # Query only non-sensitive fields. Serial numbers, UUIDs, and processes are excluded.
        if metrics="$(nvidia-smi \
            --query-gpu=index,pci.bus_id,driver_version,temperature.gpu,memory.total,memory.used,utilization.gpu,utilization.memory,power.draw,power.limit,power.default_limit \
            --format=csv,noheader,nounits 2>&1)"; then
            while IFS= read -r row; do
                if [[ -n "$row" ]]; then
                    verify_gpu_row "$row"
                fi
            done <<< "$metrics"
        else
            warn "NVIDIA telemetry query failed: ${metrics}"
            warn "Run nvidia-smi manually and compare its user-space and kernel-module versions."
        fi
    fi

    section "PRIME status"
    if mode="$(get_prime_mode)"; then
        printf '  Current PRIME mode: %s\n' "$mode"
    else
        warn "Unable to determine PRIME mode with prime-select."
    fi

    printf '%s\n' "Telemetry is a snapshot. N/A or inactive modules can be normal; readings alone do not prove hardware failure."
}
