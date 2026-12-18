#!/bin/bash
set -euo pipefail

main::clean ()
{
    dnf clean all
}

main::main ()
{
    dnf -y install \
        --exclude plasma-welcome \
        plasma-workspace \
        plasma-login-manager

    systemctl enable plasmalogin.service

    main::clean
}

main::main
