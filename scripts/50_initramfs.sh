#!/bin/bash
set -euo pipefail

# Generate the initramfs with the bootc dracut module so it can mount the
# composefs deployment; mkinitcpio cannot. Deployments carry a composefs
# kernel argument and boot through bootc-root-setup.service from the module.

mkdir -p /usr/lib/dracut/dracut.conf.d

printf 'reproducible=yes\nhostonly=no\ncompress=zstd\nadd_dracutmodules+=" bootc "\n' \
    > /usr/lib/dracut/dracut.conf.d/30-bootc-build.conf

# dracut falls back to the running kernel (the build host's) when no kernel
# version is given, which either fails or silently produces an initramfs with
# modules for the wrong kernel on builders whose kernel differs from the
# image's. Lint guarantees the image ships exactly one kernel, so take it
# from /usr/lib/modules and pass it explicitly. DRACUT_NO_XATTR avoids
# unreliable xattr setting inside container builds.
kver=$(ls /usr/lib/modules)
DRACUT_NO_XATTR=1 dracut --force "/usr/lib/modules/${kver}/initramfs.img" "$kver"
