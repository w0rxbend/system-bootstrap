#!/usr/bin/env bash
set -euo pipefail

# arch-sway (CachyOS): AppArmor and Gear Lever, per the CachyOS post-install
# guide. Runs after every module, so the flathub remote already exists.
# Run by scripts/host.sh with HOST, DISTRO and REPO_ROOT.

: "${REPO_ROOT:?run through scripts/host.sh}"

# shellcheck source=scripts/lib/common.sh
. "${REPO_ROOT}/scripts/lib/common.sh"

LIMINE_DEFAULTS=/etc/default/limine
APPARMOR_LSM="lsm=landlock,lockdown,yama,integrity,apparmor,bpf"
PARSER_CONF=/etc/apparmor/parser.conf

# AppArmor stays inactive until the kernel loads it as an LSM. A reboot applies it.
add_apparmor_lsm() {
    if [ ! -f "${LIMINE_DEFAULTS}" ] || ! have limine-update; then
        skip "Limine not found; add ${APPARMOR_LSM} to the kernel command line by hand"
        return 0
    fi
    if grep -q 'lsm=' "${LIMINE_DEFAULTS}"; then
        skip "${LIMINE_DEFAULTS} already sets lsm=; check that it lists apparmor"
        return 0
    fi
    info "Adding ${APPARMOR_LSM} to ${LIMINE_DEFAULTS}"
    printf 'KERNEL_CMDLINE[default]+=" %s"\n' "${APPARMOR_LSM}" \
        | sudo tee -a "${LIMINE_DEFAULTS}" >/dev/null
    sudo limine-update
}

# Cache compiled policy so boot does not re-parse the 1,500+ apparmor.d profiles.
enable_parser_cache() {
    local line

    for line in "write-cache" "Optimize=compress-fast" "cache-loc /etc/apparmor/earlypolicy/"; do
        if [ ! -f "${PARSER_CONF}" ] || ! grep -qxF "${line}" "${PARSER_CONF}"; then
            info "Adding '${line}' to ${PARSER_CONF}"
            printf '%s\n' "${line}" | sudo tee -a "${PARSER_CONF}" >/dev/null
        fi
    done
}

add_apparmor_lsm
enable_parser_cache
sudo systemctl enable --now apparmor.service

if have flatpak; then
    info "Installing Gear Lever"
    flatpak install -y --noninteractive flathub it.mijorus.gearlever
else
    skip "flatpak not found; Gear Lever not installed"
fi
