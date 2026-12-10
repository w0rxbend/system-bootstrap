#!/usr/bin/env bash
set -euo pipefail

# Base system: upgrade and services, then git and time settings.
# Run by scripts/host.sh after packages.<distro>, which sets HOST, DISTRO and
# REPO_ROOT.

: "${REPO_ROOT:?run through scripts/host.sh}"
: "${DISTRO:?run through scripts/host.sh}"

# shellcheck source=scripts/lib/common.sh
. "${REPO_ROOT}/scripts/lib/common.sh"

enable_network_manager() {
    if systemctl cat NetworkManager.service >/dev/null 2>&1; then
        sudo systemctl enable NetworkManager.service
    else
        skip "NetworkManager.service not installed; not enabled"
    fi
}

case "${DISTRO}" in
    arch)
        # No upgrade here: pkg_install already ran pacman -Syu for packages.arch.
        enable_network_manager
        ;;
    ubuntu)
        info "Upgrading the system"
        sudo apt-get update
        sudo DEBIAN_FRONTEND=noninteractive apt-get upgrade -y
        ;;
    *)
        die "unsupported DISTRO: ${DISTRO}"
        ;;
esac

"${REPO_ROOT}/scripts/configurations.sh"
