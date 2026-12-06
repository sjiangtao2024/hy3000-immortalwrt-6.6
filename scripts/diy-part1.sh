#!/bin/bash
set -e

grep -q "passwall_packages" feeds.conf.default || echo "src-git passwall_packages https://github.com/Openwrt-Passwall/openwrt-passwall-packages.git;main" >> feeds.conf.default
grep -q "passwall " feeds.conf.default || echo "src-git passwall https://github.com/Openwrt-Passwall/openwrt-passwall.git;main" >> feeds.conf.default
