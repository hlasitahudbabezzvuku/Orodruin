FROM docker.io/archlinux/archlinux:latest AS base

FROM base AS builder

RUN pacman -Syu --noconfirm make git rust go-md2man ostree pkgconf

WORKDIR /src

RUN git clone --depth 1 --branch v1.17.6 https://github.com/bootc-dev/bootc.git . \
    && CARGO_PROFILE_RELEASE_DEBUG=false make bin \
        CARGO_OPTIONS="--no-default-features --features install-to-disk" \
        install-all DESTDIR=/output DISABLE_DOCS=1

FROM base AS system

COPY --from=builder /output /

COPY overlay/ /

# Relocate the pacman database and cache from /var into /usr so they stay
# consistent with the image across bootc updates instead of drifting in /var.
RUN grep "= */var" /etc/pacman.conf | sed "/= *\/var/s/.*=// ; s/ //" | xargs -n1 sh -c 'mkdir -p "/usr/lib/sysimage/$(dirname $(echo $1 | sed "s@/var/@@"))" && mv -v "$1" "/usr/lib/sysimage/$(echo $1 | sed "s@/var/@@")"' '' \
    && sed -i -e "/= *\/var/ s/^#//" -e "s@= */var@= /usr/lib/sysimage@g" -e "/DownloadUser/d" /etc/pacman.conf

RUN pacman -Syu --noconfirm

RUN pacman -Sy --noconfirm \
    base \
    btrfs-progs \
    bubblewrap \
    dbus \
    dbus-glib \
    dosfstools \
    dracut \
    e2fsprogs \
    glib2 \
    linux \
    linux-firmware \
    openssh \
    ostree \
    podman \
    shadow \
    skopeo \
    xfsprogs

RUN systemctl enable systemd-networkd systemd-resolved systemd-timesyncd sshd \
    && systemctl mask systemd-firstboot.service

# Set machine-id to "uninitialized" so systemd generates a unique ID on first
# boot, and provide a default timezone so no firstboot prompt appears.
RUN echo "uninitialized" > /etc/machine-id \
    && ln -sf /usr/share/zoneinfo/UTC /etc/localtime

# Bring up any wired ethernet interface via DHCP, matching by type so the
# interface name does not matter.
RUN printf '[Match]\nType=ether\n\n[Network]\nDHCP=yes\n' \
    > /usr/lib/systemd/network/20-wired.network

# Generate the initramfs with the bootc dracut module so it can mount the
# container-based deployment; mkinitcpio cannot.
RUN --mount=type=tmpfs,dst=/tmp \
    printf "systemdsystemconfdir=/etc/systemd/system\nsystemdsystemunitdir=/usr/lib/systemd/system\n" > /usr/lib/dracut/dracut.conf.d/30-bootc-systemd.conf \
    && printf 'reproducible=yes\nhostonly=no\ncompress=zstd\nadd_dracutmodules+=" bootc "\n' > /usr/lib/dracut/dracut.conf.d/30-bootc-build.conf \
    && dracut --force "$(find /usr/lib/modules -maxdepth 1 -type d | tail -n 1)/initramfs.img"

# Replace the distribution rootfs layout with the bootc/ostree sysroot layout:
# /usr holds the image, /ostree the deployments, and the mutable paths live
# under /var, created on boot via tmpfiles.
RUN rm -rf /boot /home /root /usr/local /srv /opt /mnt /var \
    && mkdir -p /sysroot /boot /usr/lib/ostree /var \
    && ln -sT sysroot/ostree /ostree \
    && ln -sT var/roothome /root \
    && ln -sT var/srv /srv \
    && ln -sT var/opt /opt \
    && ln -sT var/mnt /mnt \
    && ln -sT var/home /home \
    && ln -sT ../var/usrlocal /usr/local \
    && printf 'd /var/opt 0755 root root -\nd /var/home 0755 root root -\nd /var/srv 0755 root root -\nd /var/mnt 0755 root root -\nd /var/usrlocal 0755 root root -\nd /var/roothome 0700 root root -\nd /run/media 0755 root root -\n' > /usr/lib/tmpfiles.d/bootc-base-dirs.conf \
    && printf '[composefs]\nenabled = yes\n[sysroot]\nreadonly = true\n' > /usr/lib/ostree/prepare-root.conf \
    && sed -i 's|^HOME=.*|HOME=/var/home|' /etc/default/useradd

LABEL containers.bootc 1

RUN bootc container lint --no-truncate

FROM system AS anar

COPY scripts/anar.sh /tmp/anar.sh
RUN /tmp/anar.sh && rm /tmp/anar.sh

FROM system AS isil

COPY scripts/isil.sh /tmp/isil.sh
RUN /tmp/isil.sh && rm /tmp/isil.sh
