#!/bin/bash
set -e

CFG_GEN="package/base-files/files/bin/config_generate"
if [ -f "$CFG_GEN" ]; then
  sed -i 's/192\.168\.6\.1/192.168.51.1/g' "$CFG_GEN"
  sed -i 's/192\.168\.1\.1/192.168.51.1/g' "$CFG_GEN"
  sed -i "s/timezone='UTC'/timezone='CST-8'/g" "$CFG_GEN"
  if ! grep -q "zonename='Asia/Shanghai'" "$CFG_GEN"; then
    sed -i "/timezone='CST-8'/a\\\t\tset system.@system[-1].zonename='Asia/Shanghai'" "$CFG_GEN"
  fi
fi
