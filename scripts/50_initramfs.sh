#!/bin/bash
set -euo pipefail

# Generate the initramfs with the bootc dracut module so it can mount the
# container-based deployment; mkinitcpio cannot.

mkdir -p /usr/lib/dracut/dracut.conf.d

printf "systemdsystemconfdir=/etc/systemd/system\nsystemdsystemunitdir=/usr/lib/systemd/system\n" \
    > /usr/lib/dracut/dracut.conf.d/30-bootc-systemd.conf

printf 'reproducible=yes\nhostonly=no\ncompress=zstd\nadd_dracutmodules+=" bootc "\n' \
    > /usr/lib/dracut/dracut.conf.d/30-bootc-build.conf

dracut --force "$(find /usr/lib/modules -maxdepth 1 -type d | tail -n 1)/initramfs.img"
