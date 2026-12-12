#!/usr/bin/env bash
set -euo pipefail
export PATH=/usr/local/sbin:/usr/local/bin:/usr/bin:/usr/sbin:/bin:/sbin
iface=${1:?missing interface}
uuid=$(timeout 2s nmcli -g GENERAL.CON-UUID device show "$iface")
[[ $uuid =~ ^[[:xdigit:]]{8}(-[[:xdigit:]]{4}){3}-[[:xdigit:]]{12}$ ]] || exit 1

# Never let a shared, multi-active profile change another device's settings.
active=$(timeout 2s nmcli -g UUID connection show --active)
[[ $(grep -Fxc "$uuid" <<<"$active") == 1 ]] || exit 1
printf '%s\n' "$uuid"
