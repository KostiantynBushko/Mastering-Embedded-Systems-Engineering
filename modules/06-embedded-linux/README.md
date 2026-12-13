# Module 06 — Embedded Linux

The Linux userspace/kernel split, and the tooling that gets a root filesystem
onto a constrained target.

## Table of contents

- [Objective](#objective)
- [Prerequisites](#prerequisites)
- [Contents](#contents)
- [Key topics](#key-topics)
- [Toolchain](#toolchain)
- [Notes](#notes)

## Objective

Build and bring up a Linux-based embedded system: cross-compiled userspace,
custom root filesystem, init system, and a network stack that actually works
on the target.

## Prerequisites

- Module 03 (embedded C)
- Module 04 (ARM architecture basics — ARM32 vs AArch64)
- Comfortable with a Linux host and shell

## Contents

| # | Note | Topic |
|---|------|-------|
| 1 | *planned* | Kernel/userspace split and the syscall boundary |
| 2 | *planned* | Cross-compilation and sysroots |
| 3 | *planned* | Building a root filesystem with Buildroot |

## Key topics

1. **Architecture of the stack** — kernel, libc, busybox, init, and the
   layers in between.
2. **Syscalls** — the ABI boundary, how a call crosses it, and the cost of a
   syscall versus a function call.
3. **Cross-toolchains** — `--sysroot`, `pkg-config`, and cross-distro
   (`crossbuild`, `qemu-user`) workflows.
4. **Root filesystems** — Buildroot versus Yocto: trade-offs in size,
   reproducibility, and maintenance burden.
5. **init** — `init`/`systemd`/`busybox init`, runlevels, and what happens
   when the boot fails.
6. **Networking** — interfaces, DHCP, static configuration, and MTU problems.

## Toolchain

```shell
docker --version
```

## Notes

*Not started yet. Use `make new-note MODULE=06-embedded-linux TITLE="..."`.*
