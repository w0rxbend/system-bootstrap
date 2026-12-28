#!/usr/bin/env bash
set -euo pipefail

# Sway: reload user units, enable gcr's SSH agent, configure GTK/Qt Dux dark
# themes, and register XDG MIME defaults (Thunar, xarchiver, swayimg, Zathura,
# Papers, mpv, g4music).
# Run by scripts/host.sh after packages.arch and this module's dotbot.yaml.

: "${REPO_ROOT:?run through scripts/host.sh}"

# shellcheck source=scripts/lib/common.sh
. "${REPO_ROOT}/scripts/lib/common.sh"

CONFIG_HOME="${XDG_CONFIG_HOME:-${HOME}/.config}"

SKBD_UNIT="${CONFIG_HOME}/systemd/user/skbd.service"
if [ ! -e "${SKBD_UNIT}" ]; then
    skip "${SKBD_UNIT} not linked; user units not reloaded"
elif ! systemctl --user daemon-reload; then
    skip "no user systemd session; run 'systemctl --user daemon-reload' after login"
fi

# gcr's SSH agent keeps unlocked keys, matching modules/niri-dms/setup.sh.
# environment.d/90-sway.conf points SSH_AUTH_SOCK at its socket.
if systemctl --user show-environment >/dev/null 2>&1; then
    info "Enabling gcr-ssh-agent.socket"
    systemctl --user enable --now gcr-ssh-agent.socket
else
    skip "no systemd user session; run: systemctl --user enable --now gcr-ssh-agent.socket"
fi

if have gsettings; then
    info "Setting GTK theme, icons, and cursor to Dux dark / Adwaita"
    gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark
    gsettings set org.gnome.desktop.interface color-scheme prefer-dark
    gsettings set org.gnome.desktop.interface icon-theme Adwaita
    gsettings set org.gnome.desktop.interface cursor-theme Adwaita
    gsettings set org.gnome.desktop.interface cursor-size 24
else
    skip "gsettings not found; GTK theme not set"
fi

# qt5ct and qt6ct require an absolute color_scheme_path (they do not expand ~),
# so generate their .conf files at setup time pointing at the linked dux.conf.
write_qtct_conf() {
    local tool="$1"
    local dir="${CONFIG_HOME}/${tool}"
    local scheme="${dir}/colors/dux.conf"

    if [ ! -e "${scheme}" ]; then
        skip "${scheme} not linked; ${tool}.conf not written"
        return 0
    fi
    mkdir -p "${dir}"
    cat >"${dir}/${tool}.conf" <<EOF
[Appearance]
color_scheme_path=${scheme}
custom_palette=true
icon_theme=Adwaita
standard_dialogs=xdgdesktopportal
style=Fusion

[Fonts]
fixed="RecMonoLinear Nerd Font Mono,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
general="RecMonoLinear Nerd Font Mono,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
EOF
}

info "Writing qt6ct and qt5ct configs for Dux dark palette"
write_qtct_conf qt6ct
write_qtct_conf qt5ct

if have xdg-mime; then
    info "Setting Thunar as the default file manager"
    xdg-mime default thunar.desktop inode/directory

    # thunar-archive-plugin runs the .tap of the archive's default app, so
    # Extract Here works only while xarchiver owns these types.
    info "Setting xarchiver as the default archive manager"
    xdg-mime default xarchiver.desktop \
        application/zip application/x-7z-compressed application/vnd.rar \
        application/x-rar application/x-tar application/gzip \
        application/x-compressed-tar application/x-bzip2 \
        application/x-bzip2-compressed-tar application/x-xz \
        application/x-xz-compressed-tar application/zstd \
        application/x-zstd-compressed-tar

    info "Setting swayimg as the default image viewer"
    xdg-mime default swayimg.desktop \
        image/png image/jpeg image/webp image/gif image/svg+xml \
        image/avif image/heif image/heic image/jxl image/bmp \
        image/tiff image/x-icon image/vnd.microsoft.icon \
        image/x-exr image/x-tga image/x-portable-anymap \
        image/x-portable-bitmap image/x-portable-graymap \
        image/x-portable-pixmap

    info "Setting Zathura as the default PDF viewer"
    xdg-mime default org.pwmt.zathura.desktop \
        application/pdf application/x-pdf application/x-ext-pdf \
        application/x-gzpdf application/x-bzpdf

    info "Setting Papers as the default DjVu/XPS/comic viewer"
    xdg-mime default org.gnome.Papers.desktop \
        image/vnd.djvu image/x-djvu application/oxps \
        application/vnd.ms-xpsdocument application/vnd.comicbook+zip \
        application/vnd.comicbook-rar application/x-cb7 application/x-cbt

    info "Setting mpv as the default video player"
    xdg-mime default mpv.desktop \
        video/mp4 video/x-matroska video/webm video/quicktime \
        video/x-msvideo video/avi video/ogg video/mpeg \
        video/x-flv video/mp2t video/3gpp video/x-ms-wmv video/x-m4v

    info "Setting g4music as the default audio player"
    xdg-mime default com.github.neithern.g4music.desktop \
        audio/mpeg audio/ogg audio/wav audio/x-flac audio/flac \
        audio/aac audio/webm audio/mp4
else
    skip "xdg-mime not found; default MIME handlers not set"
fi
