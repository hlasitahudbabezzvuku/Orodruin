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

Orodruin does not ship a graphical installer; installation runs the image's own `bootc`. Two paths exist: installing a blank machine, or converting a running Fedora ostree system.

### Fresh machine

`bootc install to-disk` wipes the target device, so back up anything to keep first. Boot a Linux live image with `podman` - a Fedora live USB works - and run the installer from Orodruin itself:

```bash
sudo podman run \
    --rm --privileged --pid=host --ipc=host \
    -v /var/lib/containers:/var/lib/containers \
    -v /dev:/dev \
    --security-opt label=type:unconfined_t \
    ghcr.io/hlasitahudbabezzvuku/orodruin-anar:latest \
    bootc install to-disk /dev/<disk>
```

The first boot asks for the root password, locale, timezone and hostname; every later boot skips it. Create your user and restore any backed-up data into `/var/home`:

```bash
useradd -m -G wheel <name>
passwd <name>
```

### Converting a running Fedora system

Install a Fedora ostree-based system - Kinoite for the example, and complete its setup wizard so the machine has a user. `rpm-ostree` can only deploy images with an `rpm` database, so the switch runs through `bootc`, which ships with Fedora. Then switch the machine onto the chosen image:

```bash
sudo bootc switch ghcr.io/hlasitahudbabezzvuku/orodruin-anar:latest
systemctl reboot
```

The switch replaces the operating system but keeps the user, locale, timezone and hostname configured during the Fedora installation. Orodruin ships no SELinux, so the image carries a `selinux=0` kernel argument in `/usr/lib/bootc/kargs.d`, which `bootc` applies to every deployment it creates. The switch pull is not verified against a signature policy.

Swap `orodruin-anar` for `orodruin-isil` for the server. After the reboot the machine runs Orodruin and is updated with `bootc upgrade` (see Operation).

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

### Deployments

Every update is added as a new deployment, and older ones are removed automatically to make room. `bootc status` shows the running and staged deployments; `ostree admin status` lists every deployment kept on disk, with the booted one marked by `*`.

A deployment can be pinned so the automatic cleanup skips it - for example to keep a known-good image before trying an update. The index is the position in the `ostree admin status` list, starting at zero:

```bash
ostree admin status            # list the deployments and their indexes
ostree admin pin 1             # keep the deployment at index 1
ostree admin pin --unpin 1     # make it eligible for cleanup again
```

Instead of an index, `pin` also accepts `booted`, `pending` or `rollback`.

### Recovery

If an update misbehaves, select the previous deployment in the boot menu, or run `bootc rollback` to make it the default again. Home directories under `/var/home` and changes in `/etc` are never touched by updates or rollbacks.
