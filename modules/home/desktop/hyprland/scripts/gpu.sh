#!/usr/bin/env bash
# Waybar module: usage and temperature of the first AMD GPU (amdgpu exposes gpu_busy_percent).
for device in /sys/class/drm/card*/device; do
    [[ -r "$device/gpu_busy_percent" ]] || continue
    read -r usage < "$device/gpu_busy_percent" || exit 0
    for sensor in "$device"/hwmon/hwmon*/temp1_input; do
        if [[ -r "$sensor" ]] && read -r temperature < "$sensor"; then
            printf '{"text":"GPU %s%% · %s°C","tooltip":"GPU usage and temperature"}\n' "$usage" "$((temperature / 1000))"
            exit 0
        fi
    done
    printf '{"text":"GPU %s%%","tooltip":"GPU usage"}\n' "$usage"
    exit 0
done
