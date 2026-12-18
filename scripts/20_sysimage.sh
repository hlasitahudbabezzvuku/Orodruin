#!/bin/bash
set -euo pipefail

# Relocate the pacman database and cache from /var into /usr so they stay
# consistent with the image across bootc updates instead of drifting in /var.
# Also stop excluding the glibc locale definitions from package extraction:
# the base image excludes all but the English ones, and 30_install.sh
# compiles locales from them.

grep "= */var" /etc/pacman.conf \
    | sed "/= *\/var/s/.*=// ; s/ //" \
    | xargs -n1 sh -c 'mkdir -p "/usr/lib/sysimage/$(dirname $(echo $1 | sed "s@/var/@@"))" && mv -v "$1" "/usr/lib/sysimage/$(echo $1 | sed "s@/var/@@")"' ''

sed -i \
    -e "/= *\/var/ s/^#//" \
    -e "s@= */var@= /usr/lib/sysimage@g" \
    -e "/DownloadUser/d" \
    -e "s| usr/share/i18n/\*||" \
    /etc/pacman.conf
