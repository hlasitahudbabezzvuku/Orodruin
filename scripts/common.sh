#!/bin/bash
set -euo pipefail
shopt -s nullglob

repo::terra ()
{
    dnf -y install \
        --nogpgcheck \
        --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' \
        terra-release \
        terra-gpg-keys
}

nvidia::install ()
{
    dnf -y install \
        kernel-devel-matched \
        akmod-nvidia \
        xorg-x11-drv-nvidia \
        xorg-x11-drv-nvidia-cuda

    akmods --force --kernels "$(ls /lib/modules)"
}

nvidia::check ()
{
    declare -ar kmods=( /lib/modules/*/extra/nvidia/nvidia.ko* )
    if (( ${#kmods[@]} == 0 )); then
        echo "nvidia kmod missing after akmods" >&2
        exit 1
    fi

    declare -r license=$( modinfo "${kmods[0]}" )
    if [[ $license != *"Dual MIT/GPL"* ]]; then
        echo "nvidia kmod is not the open variant" >&2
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

    nvidia::install
    nvidia::check

    main::clean
}

main::main
