#!/bin/bash
set -euo pipefail

# Upgrade the base system and install the packages every image needs, then
# remove the build-time artifacts: the pacman package cache and log, and the
# empty legacy X11 socket directories inherited from the base image.
#
# The ostree package stays although nothing invokes ostree: the bootc binary
# links libostree at runtime.

pacman -Syu --noconfirm \
    base \
    btrfs-progs \
    bubblewrap \
    dbus \
    dbus-glib \
    dosfstools \
    dracut \
    e2fsprogs \
    glib2 \
    linux \
    linux-firmware \
    networkmanager \
    openssh \
    ostree \
    podman \
    polkit \
    shadow \
    skopeo \
    wpa_supplicant \
    xfsprogs

# Reinstall glibc to extract the locale definitions the base image excludes
# from package extraction.
pacman -S --noconfirm glibc

# Compile every UTF-8 locale: /etc/locale.conf carried over by the rebase can
# name any of them, and /usr is read-only at runtime, so the image has to
# already contain them.
sed -Ei 's/^#([a-z]{2,3}_[^#]*UTF-8.*)$/\1/' /etc/locale.gen
locale-gen

rm -rf /usr/lib/sysimage/cache/pacman/pkg/* \
    /tmp/.X11-unix /tmp/.XIM-unix /tmp/.ICE-unix /tmp/.font-unix

rm -f /usr/lib/sysimage/log/pacman.log
