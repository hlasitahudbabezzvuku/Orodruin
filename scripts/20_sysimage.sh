#!/bin/bash
set -euo pipefail

# Relocate the pacman database and cache from /var into /usr so they stay
# consistent with the image across bootc updates instead of drifting in /var.

grep "= */var" /etc/pacman.conf \
    | sed "/= *\/var/s/.*=// ; s/ //" \
    | xargs -n1 sh -c 'mkdir -p "/usr/lib/sysimage/$(dirname $(echo $1 | sed "s@/var/@@"))" && mv -v "$1" "/usr/lib/sysimage/$(echo $1 | sed "s@/var/@@")"' ''

sed -i \
    -e "/= *\/var/ s/^#//" \
    -e "s@= */var@= /usr/lib/sysimage@g" \
    -e "/DownloadUser/d" \
    /etc/pacman.conf
