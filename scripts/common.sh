#!/bin/bash
set -euo pipefail

repo::fusion ()
{
    for attempt in 1 2 3; do
        if dnf -y install \
            https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-rawhide.noarch.rpm \
            https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-rawhide.noarch.rpm; then
            return 0
        fi
        echo "rpmfusion bootstrap failed (attempt ${attempt}/3), retrying in 30s" >&2
        sleep 30
    done
    return 1
}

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
    repo::fusion
    repo::terra

    nvidia::nvidia

    main::clean
}

main::main
