#!/bin/bash
set -euo pipefail

main::clean ()
{
    dnf clean all
}

main::main ()
{
    dnf -y install \
        @headless-management

    systemctl enable cockpit.socket

    main::clean
}

main::main
