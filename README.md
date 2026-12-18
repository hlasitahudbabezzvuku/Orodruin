<div align="center">
    <h1>Orodruin</h1>
    <h3>"I can’t carry it for you, but I can carry you."</h3><br>
    <div>
        <img src="https://img.shields.io/badge/FEDORA-111f33?style=for-the-badge&logo=fedora&logoColor=0f1824&labelColor=88aaff">
        <img src="https://img.shields.io/badge/BOOTC-111f33?style=for-the-badge&logo=docker&logoColor=0f1824&labelColor=88aaff">
        <img src="https://img.shields.io/badge/NVIDIA-111f33?style=for-the-badge&logo=nvidia&logoColor=0f1824&labelColor=88aaff">
        <img src="https://img.shields.io/badge/ACTIONS-111f33?style=for-the-badge&logo=github&logoColor=0f1824&labelColor=88aaff">
    </div>
</div><br>

Orodruin builds rolling-release Fedora images on top of the `rawhide` branches, managed with `bootc` so every update is a tested, atomic image swap with an automatic fallback to the previous image at boot.

## Variants

<div align="center">

| Name | Image | Role |
| :--- | :--- | :--- |
| Anar | `ghcr.io/hlasitahudbabezzvuku/orodruin-anar` | Workstation with a Plasma desktop |
| Isil | `ghcr.io/hlasitahudbabezzvuku/orodruin-isil` | Headless server with Cockpit and SSH |

</div>

Both are built from Fedora rawhide and published as `latest` and with the commit SHA.

## Install

Installation runs the chosen image itself in a privileged container and writes it to a block device. Boot any Linux with `podman` and run:

```bash
podman run --rm --privileged --pid=host --ipc=host \
    -v /var/lib/containers:/var/lib/containers \
    -v /dev:/dev \
    --security-opt label=type:unconfined_t \
    ghcr.io/hlasitahudbabezzvuku/orodruin-anar:latest \
    bootc install to-disk --wipe /dev/sdX
```

- The entire target device is wiped, so check the device name twice.
- The image ships without user accounts. To inject an SSH key for root, add `-v ./authorized_keys:/authorized_keys:ro` and pass `--root-ssh-authorized-keys /authorized_keys` to `bootc install to-disk`.
- The NVIDIA kernel module is unsigned, so disable Secure Boot in the firmware before booting.

Swap `orodruin-anar` for `orodruin-isil` for the server.

## NVIDIA

All images ship the open NVIDIA kernel module, prebuilt at image build time against the kernel in the image, together with the userspace driver and CUDA libraries from RPM Fusion.
