# Module 02 — Yocto

The OpenEmbedded build system: layer model, image recipes, and producing a
custom Linux distribution for your hardware.

## Table of contents

- [Objective](#objective)
- [Prerequisites](#prerequisites)
- [Contents](#contents)
- [Key topics](#key-topics)
- [Quick reference](#quick-reference)
- [Notes](#notes)

## Objective

Build a custom Yocto image with your own package, layer, and configuration —
and understand exactly what happens between `bitbake` and the resulting image.

## Prerequisites

- Module 06 (embedded Linux)
- A Linux host with the build dependencies installed

## Contents

| # | Note | Topic |
|---|------|-------|
| 1 | [Set-up environment](1.setup-environment.md) | Host packages, Poky clone, build directory layout |
| 2 | [Build minimal Linux image](2.build-image.md) | `core-image-minimal`, building, and running under QEMU |
| 3 | [Create meta layer](3.create-meta-layer.md) | Custom layer skeleton, recipes, and packing an app into the image |
| 4 | [Add a third-party meta layer](4.add-a-third-party-meta-layer.md) | Consuming a layer you did not write, and adding it to a build |
| 5 | [Kernel config fragment](5.kernel-config-fragment.md) | Changing kernel configuration with `.cfg`/`.scc` fragments that survive a rebuild |
| 6 | [Flash the image to a USB stick](6.flash-the-image-to-a-usb-stick.md) | Kickstart files, `wic` disk images, and booting from removable media |

## Key topics

1. **Architecture** — metadata layers, recipes, and how BitBake resolves a
   dependency graph into a build.
2. **Layer model** — `bblayers.conf`, layer priorities, and why layer ordering
   matters.
3. **Recipes** — `_append`, `_bbappend`, `_inc`, and the difference between
   overriding and extending.
4. **Third-party layers** — adding a layer you did not write and reading its
   `conf/layer.conf` contract.
5. **Images** — `core-image-minimal` and friends, `IMAGE_INSTALL`,
   `IMAGE_FSTYPES`, and bootable disk images built from a `WKS_FILE`
   kickstart.
6. **Packaging your app** — a recipe that builds a C++ binary and installs it
   into the root filesystem.
7. **SDK and tooling** — `bitbake -c populate_sdk`, `devtool`, and
   `eclipse-autotools`.
8. **Debugging the build** — reading `do_fetch`, `do_compile`, and
   `do_package` failures; `bitbake -g`, `bbhowto`, and `devshell`.
9. **Kernel configuration** — authoring a config fragment with `menuconfig`
   and `diffconfig`, and delivering it as a `.cfg`/`.scc` kernel feature
   from your own layer.

## Quick reference

```shell
bitbake core-image-minimal       # build
bitbake -c compile myapp         # build one recipe only
bitbake -e core-image-minimal    # dump the parsed environment
bitbake-layers show-layers       # list layers and their priorities
bitbake-layers add-layer <path>  # add a third-party layer to the build
bitbake-layers show-recipes <r>  # find which layer provides a recipe
bitbake -c menuconfig linux-yocto   # open the kernel config menu
bitbake -c diffconfig linux-yocto   # dump the change as a fragment
wic ls <image>.wic                # list the partitions of a disk image
wic write <image>.wic /dev/sdX    # write a disk image to a stick
```

## Notes

Use `make new-note MODULE=02-yocto TITLE="..."` to continue this module.
