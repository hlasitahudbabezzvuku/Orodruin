FROM docker.io/archlinux/archlinux:latest AS base

FROM base AS builder

RUN pacman -Syu --noconfirm make git rust go-md2man ostree pkgconf

WORKDIR /src

RUN git clone --depth 1 --branch v1.17.6 https://github.com/bootc-dev/bootc.git . \
    # No features: the default selinux feature links libselinux, which
    # Arch userspace does not ship.
    && CARGO_PROFILE_RELEASE_DEBUG=false make bin \
        CARGO_OPTIONS="--no-default-features" \
        install-all DESTDIR=/output DISABLE_DOCS=1

FROM base AS system

COPY --from=builder /output /

COPY overlay/ /

COPY scripts/20_sysimage.sh /scripts/
RUN /scripts/20_sysimage.sh

COPY scripts/30_install.sh /scripts/
RUN /scripts/30_install.sh

RUN systemctl enable \
    NetworkManager \
    systemd-resolved \
    systemd-timesyncd \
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
