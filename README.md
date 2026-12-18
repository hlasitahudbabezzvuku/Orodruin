<div align="center">
    <h1>Orodruin</h1>
    <h3>"I can’t carry it for you, but I can carry you."</h3><br>
    <div>
        <img src="https://img.shields.io/badge/ARCH-111f33?style=for-the-badge&logo=archlinux&logoColor=0f1824&labelColor=88aaff">
        <img src="https://img.shields.io/badge/BOOTC-111f33?style=for-the-badge&logo=docker&logoColor=0f1824&labelColor=88aaff">
        <img src="https://img.shields.io/badge/NVIDIA-111f33?style=for-the-badge&logo=nvidia&logoColor=0f1824&labelColor=88aaff">
        <img src="https://img.shields.io/badge/ACTIONS-111f33?style=for-the-badge&logo=github&logoColor=0f1824&labelColor=88aaff">
    </div>
</div><br>

Orodruin builds rolling-release Arch Linux images, managed with `bootc` so every update is atomic image swap with an automatic fallback to the previous image at boot.

## Variants

<div align="center">

| Name | Image | Role |
| :--- | :--- | :--- |
| Anar | `ghcr.io/hlasitahudbabezzvuku/orodruin-anar` | Workstation with a Plasma desktop |
| Isil | `ghcr.io/hlasitahudbabezzvuku/orodruin-isil` | Headless server with Cockpit and SSH |

</div>

Both are built from the Arch Linux repositories and published as `latest` and with the commit SHA.

## Install

Installation runs the chosen image itself in a privileged container and writes it to a block device.

> [!NOTE]
> Any Linux live image with `podman` works. The live session holds the pulled image in memory, so give the machine a few gigabytes of spare RAM.

Run:

```bash
podman run --rm --privileged --pid=host --ipc=host \
    -v /var/lib/containers:/var/lib/containers \
    -v /dev:/dev \
    --security-opt label=type:unconfined_t \
    ghcr.io/hlasitahudbabezzvuku/orodruin-anar:latest \
    bootc install to-disk --wipe /dev/sdX
```

`bootc` creates a standard GPT layout: an EFI system partition plus a root filesystem and installs the bootloader, so no manual partitioning is involved.

> [!TIP]
> Swap `orodruin-anar` for `orodruin-isil` for the server variant.

- The entire target device is wiped, so check the device name twice.
- On first boot the console asks for the keymap, locale, timezone, the root password and the first user.
- For headless machines, inject a root SSH key instead: add `-v ./authorized_keys:/authorized_keys:ro` and pass `--root-ssh-authorized-keys /authorized_keys` to `bootc install to-disk`.

## Operation

### Privileges

Use `run0` to run commands as root; it is systemd's replacement for `sudo` and authorizes through polkit against your `wheel` membership:

```bash
run0 systemctl restart sshd
```

### Updates

`bootc upgrade` fetches the newly published image and stages it; the running system is untouched until you reboot. Add `--apply` to reboot into it immediately. Updates are manual; the machine never upgrades on its own.

```bash
bootc status            # show the running and staged deployments
bootc upgrade           # stage the next image
bootc upgrade --apply   # stage and reboot into it
```

### Recovery

If an update misbehaves, select the previous deployment in the boot menu, or run `bootc rollback` to make it the default again. Home directories under `/var/home` and changes in `/etc` are never touched by updates or rollbacks.
