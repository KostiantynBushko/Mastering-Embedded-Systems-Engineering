# Build a minimal Linux distribution

**Module:** 01
**Lab:** 01-01

## Goal

Build a complete Linux distribution from upstream sources — kernel, userland,
initramfs and root filesystem — boot it under QEMU, and prove that the
root filesystem is a real, writable, persistent filesystem rather than a
tmpfs in RAM.

## Prerequisites

- Host: Linux with `gcc`, `make`, `wget`, `cpio`, `gzip`, `mkfs.ext4`,
  `mount` and `qemu-system-x86_64`
- About 2 GB of free disk and 15 minutes for the first kernel build
- `sudo` rights, for the loop device the build attaches in step 2
- Reading:
  [note 1](../../modules/01-minimal-linux-distro/1.build-the-kernel.md),
  [note 2](../../modules/01-minimal-linux-distro/2.build-busybox.md),
  [note 3](../../modules/01-minimal-linux-distro/3.build-an-initramfs.md),
  [note 4](../../modules/01-minimal-linux-distro/4.build-a-rootfs-image.md),
  [note 5](../../modules/01-minimal-linux-distro/5.boot-and-troubleshoot.md)

## Steps

### 1. Get the build script

The script in this lab directory does the whole build.
Copy it somewhere you can run it from:

```shell
mkdir -p ~/distro-build
cp build-distro.sh ~/distro-build/
chmod +x ~/distro-build/build-distro.sh
```

### 2. Run the build

```shell
./build-distro.sh ~/distro
```

The script downloads the kernel and BusyBox sources, builds both, and
produces three artifacts in `~/distro`.
The kernel build is the long part — expect ten to twenty minutes the first
time.

The versions are pinned in the script and can be overridden from the
environment:

```shell
BUSYBOX_VERSION=1.36.1 ./build-distro.sh ~/distro
```

The names are the same ones the notes use — `KERNEL_VERSION` and
`BUSYBOX_VERSION` — so a version pinned in the notes and a version pinned
in the script are the same knob.

Expected at the end:

```text
== artifacts
-rw-r--r-- 1 user user  15M ... bzImage
-rw-r--r-- 1 user user 1.3M ... initrd.img
-rw-r--r-- 1 user user 200M ... rootfs.ext4
```

The initramfs is gzipped, which is why it is smaller than the BusyBox
binary it carries.

### 3. Check the artifacts

```shell
file ~/distro/bzImage
file ~/distro/rootfs.ext4
```

Expected: a bootable kernel image, and an ext4 filesystem.

### 4. Boot it

```shell
qemu-system-x86_64 \
    -kernel ~/distro/bzImage \
    -initrd ~/distro/initrd.img \
    -drive file=~/distro/rootfs.ext4,format=raw,if=ide \
    -m 512 \
    -nographic \
    -append 'console=ttyS0 root=/dev/sda rw init=/sbin/init'
```

Expected: the kernel log, then the BusyBox init asking for a keypress:

```text
Please press Enter to activate this console.
```

Press Enter to get the root shell prompt.
The init prints no version banner: the default BusyBox configuration
sets `CONFIG_FEATURE_INIT_QUIET`, which silences it.

### 5. Prove that the root filesystem is the real one

Inside the shell:

```shell
mount | head -3
ls /
cat /etc/inittab
```

Expected: `/dev/sda` mounted on `/`, and the `inittab` from the image.

### 6. Prove that it is writable and persistent

```shell
echo "lab 01-01" > /root/proof.txt
cat /root/proof.txt
```

Power the machine off with `poweroff`, boot it again with the same
command, and check the file:

```shell
cat /root/proof.txt
```

Expected: `lab 01-01`.
The file survived because it lives on the disk image, not in RAM.

`poweroff` and not `poweroff -f`: the plain command runs the `::shutdown`
action from `/etc/inittab`, which is the `umount -a -r` from note 4, so the
filesystem is clean when the machine stops.
`-f` halts without it, and the next boot reports
`EXT4-fs (sda): warning: mounting unchecked fs`.

### 7. Break it on purpose

The root device is a constant in the initramfs `init` script, not a value
read from the kernel command line.
Prove it: boot with a `root=` that names a device that does not exist.

```shell
qemu-system-x86_64 \
    -kernel ~/distro/bzImage \
    -initrd ~/distro/initrd.img \
    -drive file=~/distro/rootfs.ext4,format=raw,if=ide \
    -nographic \
    -append 'console=ttyS0 root=/dev/sdz rw'
```

Expected: the system boots normally.
The init script mounts `/dev/sda` from its own constant, so the wrong
`root=` on the command line is ignored.

Now break the constant itself.
Edit the init script and rebuild the initramfs:

```shell
sed -i 's|^root_dev=.*|root_dev=/dev/sdz|' ~/distro/initrd/init
(cd ~/distro/initrd && find . | cpio -o -H newc | gzip > ../initrd.img)
```

Boot again with the command from step 4.

Expected: the message `cannot mount /dev/sdz as the root filesystem`,
followed by a shell prompt.
The message names the device from the constant, so the failure says which
device was wrong.

Put the constant back and rebuild the initramfs before you go on:

```shell
sed -i 's|^root_dev=.*|root_dev=/dev/sda|' ~/distro/initrd/init
(cd ~/distro/initrd && find . | cpio -o -H newc | gzip > ../initrd.img)
```

Then boot with the initramfs shell instead of the init script, and look at
the disk from the inside:

```shell
qemu-system-x86_64 \
    -kernel ~/distro/bzImage \
    -initrd ~/distro/initrd.img \
    -drive file=~/distro/rootfs.ext4,format=raw,if=ide \
    -nographic \
    -append 'console=ttyS0 rdinit=/bin/sh'
```

```shell
mount -t devtmpfs devtmpfs /dev
ls /dev/sd*
blkid /dev/sda
mkdir -p /mnt && mount -t ext4 /dev/sda /mnt && ls /mnt
```

Expected: `/dev/sda` present, the `rootfs` label, and the populated tree.

Note the two details: `/dev` has to be mounted by hand, because `rdinit`
replaced the init script that would have mounted it, and `mount` needs the
filesystem type, because the initramfs has no `/etc/filesystems` for
BusyBox to consult.

### 8. Measure the result

```shell
ls -lh ~/distro/bzImage ~/distro/initrd.img
du -sh ~/distro/rootfs.ext4
```

Record the numbers in the findings section below.
Compare them with the size of a `core-image-minimal` from
[module 02](../../modules/02-yocto/2.build-image.md) — that is the value of
building by hand.

## Verification

- [ ] `build-distro.sh` completes without error and produces `bzImage`,
      `initrd.img` and `rootfs.ext4`
- [ ] `file ~/distro/bzImage` reports a bootable kernel image
- [ ] The system boots to a root shell with no panic
- [ ] `mount` shows `/dev/sda` mounted on `/`
- [ ] `/etc/inittab` from the image is visible in the running system
- [ ] A file written to `/root` survives a reboot
- [ ] A wrong root device in the init script produces an error that names the device
- [ ] `rdinit=/bin/sh` gives a shell even when the init script is broken
- [ ] The size of each artifact is recorded in the findings

## Findings

<!-- Leave this section blank. Fill it in after you complete the lab:
     what you measured, what broke, how you diagnosed it, and the fix. -->

## Cleanup

```shell
rm -rf ~/distro
```

The loop device is detached by the build script; check that nothing is left
behind:

```shell
losetup -a
```

Expected: no entry for `rootfs.ext4`.
