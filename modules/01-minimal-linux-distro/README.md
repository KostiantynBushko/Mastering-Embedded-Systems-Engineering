# Module 01 — Minimal Linux Distro

Build a Linux distribution from nothing: kernel, userland, init, and a
root filesystem image — every artifact produced by hand, with no build
system in between.

## Table of contents

- [Objective](#objective)
- [Prerequisites](#prerequisites)
- [Contents](#contents)
- [Key topics](#key-topics)
- [The three artifacts](#the-three-artifacts)
- [Toolchain](#toolchain)
- [Reference implementation](#reference-implementation)
- [Notes](#notes)

## Objective

Produce a bootable Linux system from upstream sources and understand every
step between "I downloaded a tarball" and "the kernel gave me a shell".

By the end of the module you will have a kernel image, an initial RAM
filesystem, and an ext4 root filesystem, and you will be able to boot them
under QEMU and explain what happens at each stage of the boot.

## Prerequisites

- Module 06 (embedded Linux) — the kernel/userspace split
- A Linux host with a C toolchain, `make`, `wget`, `cpio` and `qemu-system-x86_64`
- Roughly 2 GB of free disk and 15 minutes for the first kernel build
- Another 2 GB and 15 minutes for the second kernel of note 6

## Contents

| # | Note | Topic |
|---|------|-------|
| 1 | [Build the kernel](1.build-the-kernel.md) | Fetching upstream sources, `defconfig`, and producing `bzImage` |
| 2 | [Build BusyBox](2.build-busybox.md) | One static binary as the whole userland, and its applet symlinks |
| 3 | [Build an initramfs](3.build-an-initramfs.md) | The first user-space process, and packing a `cpio` archive |
| 4 | [Build a root filesystem image](4.build-a-rootfs-image.md) | Loop devices, `mkfs.ext4`, populating the tree, and `switch_root` |
| 5 | [Boot and troubleshoot](5.boot-and-troubleshoot.md) | Kernel command line, QEMU flags, and the failures you will hit |
| 6 | [Prepare a bootable USB stick](6.prepare-a-usb-stick.md) | The distribution on removable media, in three layouts |

## Key topics

1. **The boot chain** — what the bootloader hands to the kernel, and what
   the kernel hands to the first user-space process.
2. **Kernel configuration** — what `defconfig` gives you, and the four
   options that decide whether an initramfs and an IDE disk work at all.
3. **Static linking** — why a userland that must run before any library is
   mounted has to be statically linked.
4. **BusyBox applets** — one binary, many names, and how the symlink farm
   is built.
5. **init** — the contract the kernel expects of `/init` and `/sbin/init`,
   and what happens when it is not met.
6. **The `cpio`/`newc` format** — the archive format the kernel itself
   unpacks, and why the file list must be relative.
7. **Loop devices** — mapping a block device onto a regular file, and the
   `losetup`/`mount`/`umount`/`detach` lifecycle.
8. **Switching root** — `switch_root` versus `chroot`, and why the old root
   must be unmounted.
9. **Failure diagnosis** — reading a panic message and mapping it back to
   the configuration option that caused it.
10. **The built-in initramfs** — `CONFIG_INITRAMFS_SOURCE`, and how the
    kernel build packs a directory tree into the image.
11. **Removable media** — the EFI System Partition, the removable-media
    boot path, and why a stick is written as an image file first.

## The three artifacts

A Linux system is three files, and this module builds each one by hand.

| Artifact | Built by | Loaded by | Notes |
|----------|----------|-----------|-------|
| `bzImage` | the kernel build | the bootloader | contains no userland |
| `initrd.img` | `cpio` over a directory tree | the kernel | unpacked into a tmpfs, `/init` is run |
| `rootfs.ext4` | `mkfs.ext4` over a file | the kernel, via `root=` | the writable root filesystem |

## Toolchain

```shell
gcc --version
make --version
wget --version
cpio --version
qemu-system-x86_64 --version
```

## Reference implementation

The module is derived from a working implementation kept at
`~/NOTES/Linux-Distro/linux-distro-busybox`, which pins Linux 7.0 and
BusyBox 1.38.0.
The lab in this module carries a cleaned-up version of its build script.

The notes pin the same two versions in `~/distro/env.sh`, which every note
sources:

```shell
export KERNEL_VERSION=7.0
export BUSYBOX_VERSION=1.38.0
```

The lab's build script takes the same two names as environment overrides,
so a version pinned in the notes and a version pinned in the script are
the same knob.

## Notes

Use `make new-note MODULE=01-minimal-linux-distro TITLE="..."` to continue
this module.
