# Mastering Embedded Systems Engineering

Course notes and hands-on labs for building production-grade embedded systems —
from bare-metal C on an ARM Cortex-M up to Linux-based devices with Yocto,
custom kernel drivers, and OTA update infrastructure.

**Audience:** engineers with C and Linux fundamentals who want to go deep on
embedded platform work.
**Format:** each module is a sequence of numbered notes (`N.topic-slug.md`)
plus labs under [`labs/`](labs/).

---

## Course map

| # | Module | Focus | Status |
|---|--------|-------|--------|
| 01 | [C for Embedded](modules/01-c-embedded/) | Language subset, memory model, volatile, MISRA C, toolchains | 🔜 |
| 02 | [Bare-Metal ARM](modules/02-bare-metal-arm/) | Cortex-M startup, linker scripts, MMIO, interrupts, clock trees | 🔜 |
| 03 | [RTOS](modules/03-rtos/) | FreeRTOS/Zephyr, tasks, queues, sync primitives, timing analysis | 🔜 |
| 04 | [Embedded Linux](modules/04-embedded-linux/) | Kernel/userspace split, init, filesystems, Buildroot, networking | 🔜 |
| 05 | [Yocto](modules/05-yocto/) | Layer model, image building, custom meta-layers, SDK | 🚧 |
| 06 | [Kernel Drivers](modules/06-kernel-drivers/) | Char/block devices, device tree, platform model, I2C/SPI, PM | 🔜 |
| 07 | [Boot & OTA](modules/07-boot-ota/) | U-Boot, initramfs, secure boot, A/B partitions, RAUC/Mender | 🔜 |
| 08 | [Debugging & Testing](modules/08-debug-testing/) | JTAG/GDB, tracing, perf, unit/HIL testing, CI integration | 🔜 |
| 09 | [Minimal Linux Distro](modules/09-minimal-linux-distro/) | Kernel, BusyBox, initramfs, root filesystem — built by hand | 🚧 |

Status legend: 🔜 not started · 🚧 in progress · ✅ complete

---

## Layout

```text
.
├── README.md              # this file — course map and workflow
├── CONTRIBUTING.md        # note/lab authoring conventions
├── Makefile               # lint, index, and helper targets
├── docs/                  # cross-cutting reference material
├── modules/               # one directory per course module
│   └── NN-topic/
│       └── N.note-slug.md
├── labs/                  # hands-on exercises, one directory per lab
└── scripts/               # tooling used by the Makefile
```

---

## Workflow

1. **Read the note.** Each note is self-contained: concept → why it matters →
   how to apply it on real hardware or in an emulator.
2. **Do the lab.** Labs live in [`labs/`](labs/) and are numbered to match the
   module they belong to (`lab-05-01-*`).
3. **Record findings.** Add what you measured, what broke, and the fix to the
   bottom of the lab file. The notes are the deliverable.

Notes are written in Markdown and linted with `markdownlint` — see
[`make lint`](Makefile).

---

## Quick start

```shell
git clone <this-repo>
cd Mastering-Embedded-Systems-Engineering

make lint      # markdownlint over all notes
make index     # regenerate docs/INDEX.md (course map + note listing)
make help      # list all targets
```

### Toolchain

The labs assume a Linux host with:

| Tool | Purpose | Check |
|------|---------|-------|
| `gcc` / `arm-none-eabi-gcc` | host and cross compilers | `arm-none-eabi-gcc --version` |
| `make`, `cmake` | build systems | `make --version` |
| `docker` | reproducible Yocto / toolchain environments | `docker --version` |
| `qemu-system-*` | target emulation (Cortex-M, ARM64, x86) | `qemu-system-arm --version` |
| `bitbake` | Yocto builds (via `poky`) | `bitbake --version` |

Missing `bitbake`? See [module 05 note 1](modules/05-yocto/1.setup-environment.md)
for the Poky setup.

---

## Conventions

- **One topic per file.** Notes are numbered in reading order within a module.
- **Show the command.** Every procedure is copy-pasteable, with the expected
  output where it matters.
- **Explain the *why*.** Commands without the reasoning behind them do not
  survive contact with real hardware.
- **Cite the source.** Manual pages, kernel docs, and datasheets are linked
  inline.

See [CONTRIBUTING.md](CONTRIBUTING.md) for the full conventions.

## Fixing the AppArmor unprivileged user namespace restriction

Ubuntu 24.04 and later restrict unprivileged user namespaces by default.
Anything that needs to create a user namespace without root — container
runtimes, `newuidmap`/`newgidmap`, and the user-ID setup that some build
sandboxes perform — fails while the restriction is in place.

Check whether it is active:

```shell
sysctl kernel.apparmor_restrict_unprivileged_userns
```

```text
kernel.apparmor_restrict_unprivileged_userns = 1
```

A value of `1` means the restriction is on. Allow user namespaces for the
current session:

```shell
sudo sysctl -w kernel.apparmor_restrict_unprivileged_userns=0
```

This is a runtime change and does not survive a reboot.
To make it permanent, write the same key to `/etc/sysctl.d/`:

```text
kernel.apparmor_restrict_unprivileged_userns=0
```
