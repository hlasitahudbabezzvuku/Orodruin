#!/bin/bash
set -euo pipefail

# Replace the distribution rootfs layout with the bootc sysroot layout:
# /usr holds the image, deployments live under /sysroot as composefs state
# directories, and the mutable paths live under /var, created on boot via
# tmpfiles.

rm -rf /boot /home /root /usr/local /srv /opt /mnt /var

mkdir -p /sysroot /boot /var

ln -sT var/roothome /root
ln -sT var/srv /srv
ln -sT var/opt /opt
ln -sT var/mnt /mnt
ln -sT var/home /home
ln -sT ../var/usrlocal /usr/local

printf '%s\n' \
    'd /var/opt 0755 root root -' \
    'd /var/home 0755 root root -' \
    'd /var/srv 0755 root root -' \
    'd /var/mnt 0755 root root -' \
    'd /var/usrlocal 0755 root root -' \
    'd /var/roothome 0700 root root -' \
    'd /run/media 0755 root root -' \
    > /usr/lib/tmpfiles.d/bootc-base-dirs.conf

sed -i 's|^HOME=.*|HOME=/var/home|' /etc/default/useradd
