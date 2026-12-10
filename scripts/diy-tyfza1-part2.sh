#!/bin/bash
set -e

LAN_IP="${LAN_IP:-192.168.10.1}"

# Validate LAN_IP is a syntactically valid IPv4 address (0-255 per octet)
if ! [[ "$LAN_IP" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
  echo "ERROR: LAN_IP='$LAN_IP' is not a valid IPv4 address." >&2
  exit 1
fi
IFS='.' read -r -a _lan_octets <<< "$LAN_IP"
for _octet in "${_lan_octets[@]}"; do
  if ((10#$_octet > 255)); then
    echo "ERROR: LAN_IP='$LAN_IP' is not a valid IPv4 address (octet out of range)." >&2
    exit 1
  fi
done

CFG_GEN="package/base-files/files/bin/config_generate"
if [ -f "$CFG_GEN" ]; then
  sed -i "s/192\.168\.6\.1/${LAN_IP}/g" "$CFG_GEN"
  sed -i "s/192\.168\.1\.1/${LAN_IP}/g" "$CFG_GEN"
  if ! grep -q "${LAN_IP}" "$CFG_GEN"; then
    echo "ERROR: LAN_IP '${LAN_IP}' not found in ${CFG_GEN}; upstream default IP may have changed." >&2
    exit 1
  fi
  sed -i "s/timezone='UTC'/timezone='CST-8'/g" "$CFG_GEN"
  if ! grep -q "zonename='Asia/Shanghai'" "$CFG_GEN"; then
    sed -i "/timezone='CST-8'/a\\\t\tset system.@system[-1].zonename='Asia/Shanghai'" "$CFG_GEN"
  fi
fi
