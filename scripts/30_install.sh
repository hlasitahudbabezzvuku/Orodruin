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
    openssh \
    ostree \
    podman \
    shadow \
    skopeo \
    xfsprogs

rm -rf /usr/lib/sysimage/cache/pacman/pkg/* \
    /tmp/.X11-unix /tmp/.XIM-unix /tmp/.ICE-unix /tmp/.font-unix

rm -f /usr/lib/sysimage/log/pacman.log
