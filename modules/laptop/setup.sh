#!/usr/bin/env bash
set -euo pipefail

# Laptop: Bluetooth, and thermald on Intel CPUs.
# Run by scripts/host.sh after packages.<distro>, with HOST, DISTRO and REPO_ROOT.

: "${REPO_ROOT:?run through scripts/host.sh}"
: "${DISTRO:?run through scripts/host.sh}"

# shellcheck source=scripts/lib/common.sh
. "${REPO_ROOT}/scripts/lib/common.sh"

enable_service bluetooth.service

# thermald supports Intel CPUs only, so it is not in packages.<distro>.
if grep -q '^vendor_id.*GenuineIntel' /proc/cpuinfo; then
    info "Installing thermald"
    pkg_install_names "${DISTRO}" thermald
    enable_service thermald.service
else
    skip "not an Intel CPU; thermald not installed"
fi
