#!/bin/bash
set -euo pipefail

repo::fusion ()
{
    curl -fsSL --retry 5 --retry-all-errors --retry-delay 5 \
        -o /tmp/rpmfusion-free-release.rpm \
        https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-rawhide.noarch.rpm \
        -o /tmp/rpmfusion-nonfree-release.rpm \
        https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-rawhide.noarch.rpm

    dnf -y install /tmp/rpmfusion-free-release.rpm /tmp/rpmfusion-nonfree-release.rpm
    rm -f /tmp/rpmfusion-*.rpm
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
