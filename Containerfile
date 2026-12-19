FROM docker.io/archlinux/archlinux:latest AS base

FROM base AS builder

RUN pacman -Syu --noconfirm make git rust ostree pkgconf

WORKDIR /src

RUN git clone --depth 1 --branch v1.17.6 https://github.com/bootc-dev/bootc.git . \
    # No default features: the selinux feature links libselinux, which
    # Arch userspace does not ship. install-to-disk stays enabled: the
    # image's own bootc is the installer for fresh machines. The ostree
    # package below is required to build: bootc links libostree.
    && CARGO_PROFILE_RELEASE_DEBUG=false make bin \
        CARGO_OPTIONS="--no-default-features --features install-to-disk" \
        install DESTDIR=/output DISABLE_DOCS=1

FROM base AS system

COPY --from=builder /output /

COPY overlay/ /

COPY scripts/20_sysimage.sh /scripts/
RUN /scripts/20_sysimage.sh

COPY scripts/30_install.sh /scripts/
RUN /scripts/30_install.sh

# systemd-firstboot runs only while the machine-id is still uninitialized,
# asking for the root password, locale, timezone and hostname on the console
# of the first boot. Converted machines carry an initialized machine-id from
# the Fedora installation and skip it.
RUN systemctl enable \
    NetworkManager \
    systemd-resolved \
    systemd-timesyncd \
    systemd-firstboot \
    sshd

# Leave machine-id "uninitialized" so systemd generates a unique ID per
# machine on first boot.
RUN echo "uninitialized" > /etc/machine-id

COPY scripts/50_initramfs.sh /scripts/
RUN --mount=type=tmpfs,dst=/tmp /scripts/50_initramfs.sh

COPY scripts/60_sysroot.sh /scripts/
RUN /scripts/60_sysroot.sh && rm -rf /scripts

LABEL containers.bootc="1"

RUN bootc container lint --no-truncate

FROM system AS anar

COPY scripts/80_anar.sh /scripts/
RUN /scripts/80_anar.sh && rm -rf /scripts

RUN bootc container lint --no-truncate

FROM system AS isil

COPY scripts/80_isil.sh /scripts/
RUN /scripts/80_isil.sh && rm -rf /scripts

RUN bootc container lint --no-truncate
