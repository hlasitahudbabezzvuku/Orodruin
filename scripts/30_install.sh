#!/bin/bash
set -euo pipefail

# Upgrade the base system and install the packages every image needs, then
# remove the build-time artifacts: the pacman package cache and log, and the
# empty legacy X11 socket directories inherited from the base image.

pacman -Syu --noconfirm

pacman -Sy --noconfirm \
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

# Generate the default locale so systemd-firstboot offers it as a choice
# and the system does not run with a missing locale.
sed -i 's/^#en_US\.UTF-8/en_US.UTF-8/' /etc/locale.gen
locale-gen

rm -rf /usr/lib/sysimage/cache/pacman/pkg/* \
    /tmp/.X11-unix /tmp/.XIM-unix /tmp/.ICE-unix /tmp/.font-unix

rm -f /usr/lib/sysimage/log/pacman.log
