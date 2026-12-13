# Module 07 — Kernel Drivers

Writing Linux kernel modules that talk to real hardware, and integrating them
properly into a device tree–based platform.

## Table of contents

- [Objective](#objective)
- [Prerequisites](#prerequisites)
- [Contents](#contents)
- [Key topics](#key-topics)
- [Toolchain](#toolchain)
- [Notes](#notes)

## Objective

Write a character driver for a real peripheral, bind it to a device tree
node, and expose it to userspace through a stable ABI.

## Prerequisites

- Module 06 (embedded Linux)
- Module 04 (MMIO and interrupts)
- C kernel API fluency

## Contents

| # | Note | Topic |
|---|------|-------|
| 1 | *planned* | Module lifecycle and the character device ABI |
| 2 | *planned* | Device tree bindings and the platform model |
| 3 | *planned* | I2C/SPI/MMC bus drivers |

## Key topics

1. **Module basics** — `module_init`/`module_exit`, build vs. install,
   `insmod` vs. `modprobe`, and module parameters.
2. **Character devices** — `cdev`, `file_operations`, and the `open`/`read`/
   `write`/`ioctl` path from userspace.
3. **Device tree** — the binding format, `of_match_table`, `devm_` resource
   management, and how probe/defer works.
4. **Interrupts** — shared IRQs, threaded interrupts, and bottom halves.
5. **Bus drivers** — I2C, SPI, and MMC; the probe/remove lifecycle on each.
6. **Power management** — runtime PM, suspend/resume, and regulators.
7. **Debugging** — dynamic debug, ftrace, `/proc` interfaces, and reading
   `dmesg` under pressure.

## Toolchain

```shell
# Cross kernel tree for the target
make -C /path/to/linux ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- modules
```

## Notes

*Not started yet. Use `make new-note MODULE=07-kernel-drivers TITLE="..."`.*
