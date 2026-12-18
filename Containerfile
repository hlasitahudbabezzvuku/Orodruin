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

COPY scripts/20_sysimage.sh /scripts/
RUN /scripts/20_sysimage.sh

COPY scripts/30_install.sh /scripts/
RUN /scripts/30_install.sh

RUN systemctl enable \
    systemd-networkd \
    systemd-resolved \
    systemd-timesyncd \
    sshd \
    orodruin-firstboot.service

# Set machine-id to "uninitialized" so systemd treats the next boot as the
# first boot, and pull the static systemd-firstboot service into sysinit.
RUN echo "uninitialized" > /etc/machine-id \
    && mkdir -p /etc/systemd/system/sysinit.target.wants \
    && ln -s /usr/lib/systemd/system/systemd-firstboot.service \
        /etc/systemd/system/sysinit.target.wants/systemd-firstboot.service

RUN printf '[Match]\nType=ether\n\n[Network]\nDHCP=yes\n' \
    > /usr/lib/systemd/network/20-wired.network

COPY scripts/50_initramfs.sh /scripts/
RUN --mount=type=tmpfs,dst=/tmp /scripts/50_initramfs.sh

COPY scripts/60_sysroot.sh /scripts/
RUN /scripts/60_sysroot.sh && rm -rf /scripts

LABEL containers.bootc="1"

RUN bootc container lint --no-truncate

FROM system AS anar

COPY scripts/80_anar.sh /scripts/
RUN /scripts/80_anar.sh && rm -rf /scripts

FROM system AS isil

COPY scripts/80_isil.sh /scripts/
RUN /scripts/80_isil.sh && rm -rf /scripts
