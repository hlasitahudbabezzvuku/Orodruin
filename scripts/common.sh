#!/bin/bash
set -euo pipefail

repo::terra ()
{
    dnf -y install \
        --nogpgcheck \
        --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' \
        terra-release \
        terra-gpg-keys
}

nvidia::nvidia ()
{
    dnf -y install \
        kernel-devel-matched \
        akmod-nvidia \
        xorg-x11-drv-nvidia \
        xorg-x11-drv-nvidia-cuda

    akmods --force --kernels "$(ls /lib/modules)"

    if ! find /lib/modules -path '*/extra/nvidia/nvidia.ko*' | grep -q .; then
        echo "nvidia kmod missing after akmods" >&2
        exit 1
    fi
}

main::clean ()
{
    dnf -y autoremove
    dnf clean all
}

main::main ()
{
    dnf -y install distribution-gpg-keys

    repo::terra

    nvidia::nvidia

    main::clean
}

main::main
