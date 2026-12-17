FROM quay.io/fedora/fedora-bootc:rawhide AS common

RUN dnf -y install \
      https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-rawhide.noarch.rpm \
      https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-rawhide.noarch.rpm \
    && dnf -y install --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release terra-gpg-keys \
    && dnf -y install kernel-devel-matched akmod-nvidia xorg-x11-drv-nvidia-cuda \
    && akmods --force \
    && dnf -y autoremove \
    && dnf clean all

FROM common AS anar

FROM common AS isil
