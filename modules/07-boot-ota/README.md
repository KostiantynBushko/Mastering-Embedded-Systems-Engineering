# Module 07 — Boot & OTA

How the device gets from power-on to running application code, and how it
updates itself without bricking.

## Table of contents

- [Objective](#objective)
- [Prerequisites](#prerequisites)
- [Contents](#contents)
- [Key topics](#key-topics)
- [Toolchain](#toolchain)
- [Notes](#notes)

## Objective

Trace the full boot chain on a real board, implement a redundant A/B update
scheme, and verify a failed update rolls back safely.

## Prerequisites

- Module 04 (embedded Linux)
- Module 05 (Yocto — for producing the images)
- Basic storage concepts: partitions, MTD, eMMC, and UFS

## Contents

| # | Note | Topic |
|---|------|-------|
| 1 | *planned* | The boot chain: ROM to bootloader to kernel |
| 2 | *planned* | U-Boot: environment, commands, and device tree handoff |
| 3 | *planned* | A/B (redundant) OTA updates with automatic rollback |

## Key topics

1. **Boot chain** — ROM/SoC boot ROM, SPL, U-Boot, kernel, initramfs, and
   rootfs handoff.
2. **U-Boot** — `bootcmd`, the environment, `bootargs`, `boot.scr`, and
   booting over network or USB.
3. **Boot time** — measuring and cutting the time to userspace, and why
   `bootargs` console settings matter.
4. **Partitions** — MTD vs. eMMC partitions, `gpt`, and A/B slot layout.
5. **A/B updates** — writing the inactive slot, verifying it, and flipping the
   boot order atomically.
6. **Rollback** — the boot counter / health-check mechanism that detects a
   failed update and reverts.
7. **Delta updates** — binary diffing (bsdiff/xdelta/DoVi) and bandwidth
   constraints on cellular links.
8. **Secure boot** — key hierarchy, signing the image, and verifying before
   execution.
9. **Frameworks** — RAUC and Mender: what they give you versus rolling your
   own.

## Toolchain

```shell
# Inspect a U-Boot environment
strings u-boot.bin | grep -i bootcmd
```

## Notes

*Not started yet. Use `make new-note MODULE=07-boot-ota TITLE="..."`.*
