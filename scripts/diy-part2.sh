#!/bin/bash
set -e

CFG_GEN="package/base-files/files/bin/config_generate"
if [ -f "$CFG_GEN" ]; then
  sed -i 's/192\.168\.6\.1/192.168.50.1/g' "$CFG_GEN"
  sed -i 's/192\.168\.1\.1/192.168.50.1/g' "$CFG_GEN"
  sed -i "s/timezone='UTC'/timezone='CST-8'/g" "$CFG_GEN"
  if ! grep -q "zonename='Asia/Shanghai'" "$CFG_GEN"; then
    sed -i "/timezone='CST-8'/a\\\t\tset system.@system[-1].zonename='Asia/Shanghai'" "$CFG_GEN"
  fi
fi

RUST_MK="feeds/packages/lang/rust/Makefile"
if [ -f "$RUST_MK" ]; then
  sed -i 's/download-ci-llvm=true/download-ci-llvm=false/g' "$RUST_MK"
fi
