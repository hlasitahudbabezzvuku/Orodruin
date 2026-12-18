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

COPY scripts/20_sysimage.sh /scripts/
RUN /scripts/20_sysimage.sh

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

RUN echo "uninitialized" > /etc/machine-id \
    && ln -sf /usr/share/zoneinfo/UTC /etc/localtime

RUN printf '[Match]\nType=ether\n\n[Network]\nDHCP=yes\n' \
    > /usr/lib/systemd/network/20-wired.network

COPY scripts/50_initramfs.sh /scripts/
RUN --mount=type=tmpfs,dst=/tmp /scripts/50_initramfs.sh

COPY scripts/60_sysroot.sh /scripts/
RUN /scripts/60_sysroot.sh && rm -rf /scripts

LABEL containers.bootc 1

RUN bootc container lint --no-truncate

FROM system AS anar

COPY scripts/80_anar.sh /scripts/
RUN /scripts/80_anar.sh && rm -rf /scripts

FROM system AS isil

COPY scripts/80_isil.sh /scripts/
RUN /scripts/80_isil.sh && rm -rf /scripts
