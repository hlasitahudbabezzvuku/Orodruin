#!/bin/bash
set -euo pipefail

# Generate the initramfs with the ostree and bootc dracut modules so it can
# mount the container-based deployment; mkinitcpio cannot.
#
# Deployments created by rpm-ostree rebase carry no composefs kernel argument,
# so they boot through ostree-prepare-root.service from the ostree module;
# deployments created by bootc upgrade carry a composefs.digest argument and
# boot through bootc-root-setup.service from the bootc module. Both are
# required for the image to boot and keep booting across upgrades.

mkdir -p /usr/lib/dracut/dracut.conf.d

printf "systemdsystemconfdir=/etc/systemd/system\nsystemdsystemunitdir=/usr/lib/systemd/system\n" \
    > /usr/lib/dracut/dracut.conf.d/30-bootc-systemd.conf

printf 'reproducible=yes\nhostonly=no\ncompress=zstd\nadd_dracutmodules+=" ostree bootc "\n' \
    > /usr/lib/dracut/dracut.conf.d/30-bootc-build.conf

dracut --force "$(find /usr/lib/modules -maxdepth 1 -type d | tail -n 1)/initramfs.img"
