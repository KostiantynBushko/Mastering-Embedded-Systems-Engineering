# Add a third-party meta layer to a build

**Module:** 05
**Lab:** 05-01

## Goal

Add the `meta-sysinfo` third-party layer to a Yocto build, prove that
BitBake registered it, build one of its recipes, put it into an image, and
override its behaviour from your own layer without editing the third-party
layer.

## Prerequisites

- Host: Linux with the Yocto host dependencies (see
  [note 1](../../modules/05-yocto/1.setup-environment.md))
- A Poky checkout, on the `scarthgap` branch
- The `meta-sysinfo` layer available locally at
  `~/yocto/qemu-x86/third-party/sys-info/meta-sysinfo`
- Prior labs: none, but
  [note 4](../../modules/05-yocto/4.add-a-third-party-meta-layer.md) is the
  reading for this lab

## Steps

### 1. Read the layer's contract

Before adding anything, look at what the layer declares about itself.

```shell
cat ~/yocto/qemu-x86/third-party/sys-info/meta-sysinfo/conf/layer.conf
```

Record the values of `LAYERSERIES_COMPAT_meta-sysinfo` and
`BBFILE_PRIORITY_meta-sysinfo`.
`LAYERSERIES_COMPAT` must match the series of the Poky you are building
with.

### 2. Create the build directory

Point `oe-init-build-env` at the build directory explicitly.
Do not rely on the default, which is `$PWD/build`.

```shell
mkdir -p ~/yocto/qemu-x86/sources
cd ~/yocto/qemu-x86/sources/poky
source ./oe-init-build-env ~/build/sysinfo-lab
```

Confirm which configuration directory is in use:

```shell
echo "$BUILDDIR/conf"
```

The output must be the `conf/` directory you just set up.

### 3. Add the layer

```shell
bitbake-layers add-layer ~/yocto/qemu-x86/third-party/sys-info/meta-sysinfo
```

Inspect what changed:

```shell
cat ~/build/sysinfo-lab/conf/bblayers.conf
```

The `BBLAYERS` list now contains a line for `meta-sysinfo`, with the
absolute path of the layer.

### 4. Prove that BitBake registered the layer

```shell
bitbake-layers show-layers
```

Expected: four rows, with `meta-sysinfo` at priority `8`.

```text
layer                 path                                                                    priority
========================================================================================================
core                  ~/yocto/qemu-x86/sources/poky/meta                                              5
yocto                 ~/yocto/qemu-x86/sources/poky/meta-poky                                         5
yoctobsp              ~/yocto/qemu-x86/sources/poky/meta-yocto-bsp                                    5
meta-sysinfo          ~/yocto/qemu-x86/third-party/sys-info/meta-sysinfo                              8
```

If `meta-sysinfo` is missing, you are building in the wrong directory.
Go back to step 2.

### 5. Prove that the recipe resolves to that layer

```shell
bitbake-layers show-recipes mcsysteminfo
```

Expected:

```text
=== Matching recipes: ===
mcsysteminfo:
  meta-sysinfo         0.1.0
```

The layer name next to the version tells you which layer won.

### 6. Inspect the append the layer ships

```shell
bitbake-layers show-appends
```

Expected output contains:

```text
  ~/yocto/qemu-x86/third-party/sys-info/meta-sysinfo/recipes-sysinfo/mcsysteminfo/mcsysteminfo_0.1.0.bbappend
```

Read it. It disables the systemd service so that the layer does not change
the boot behaviour of an image by surprise.

### 7. Build the recipe

```shell
bitbake mcsysteminfo
```

This compiles the toolchain and the application.
Expect it to take a long time on the first run.

List the packages that were produced:

```shell
ls ~/build/sysinfo-lab/tmp/deploy/deb/*/
```

Expect `mcsysteminfo_0.1.0-r0_*.deb`, `mcsysteminfo-dev_0.1.0-r0_*.deb`,
`mcsysteminfo-staticdev_0.1.0-r0_*.deb` and
`mcsysteminfo-ptest_0.1.0-r0_*.deb`.
With the default `package_ipk` they end in `.ipk` instead.

### 8. Put it into an image

```shell
echo 'IMAGE_INSTALL:append = " mcsysteminfo"' >> ~/build/sysinfo-lab/conf/local.conf
bitbake core-image-minimal
```

Check the manifest of the image you just built:

```shell
grep mcsysteminfo ~/build/sysinfo-lab/tmp/deploy/images/qemux86-64/*.manifest
```

Expected:

```text
mcsysteminfo core2-64 0.1.0-r0
```

### 9. Override the layer from your own layer

Do not edit `meta-sysinfo`.
Create a layer of your own and put the override in a `.bbappend`.

```shell
cd ~/build/sysinfo-lab
bitbake-layers create-layer meta-product
mkdir -p meta-product/recipes-sysinfo/mcsysteminfo
```

Create `meta-product/recipes-sysinfo/mcsysteminfo/mcsysteminfo_%.bbappend`:

```bitbake
SYSTEMD_AUTO_ENABLE:mcsysteminfo = "enable"
```

Add your layer to the build and confirm both layers are present:

```shell
bitbake-layers add-layer ~/build/sysinfo-lab/meta-product
bitbake-layers show-layers
```

Now check that your append is the one being applied, and not the one that
came with `meta-sysinfo`.
BitBake prints the appends it applies when the recipe is parsed:

```shell
bitbake -e mcsysteminfo | grep -i SYSTEMD_AUTO_ENABLE
```

Expected: `enable`, not `disable`.

### 10. Break it on purpose

Comment out the `meta-sysinfo` line in `conf/bblayers.conf`, then repeat
step 4.

Expected: the layer disappears from `show-layers`, and
`bitbake-layers show-recipes mcsysteminfo` reports no matching recipe.
This is the failure you will meet in practice when someone edits the wrong
`bblayers.conf`.

Restore the line afterwards.

## Verification

- [ ] `bitbake-layers show-layers` lists `meta-sysinfo` at priority `8`
- [ ] `bitbake-layers show-recipes mcsysteminfo` attributes the recipe to
      `meta-sysinfo`
- [ ] `bitbake mcsysteminfo` completes without errors
- [ ] `tmp/deploy/deb/*/` contains the `mcsysteminfo`, `mcsysteminfo-dev`,
      `mcsysteminfo-staticdev` and `mcsysteminfo-ptest` packages
- [ ] The image manifest lists `mcsysteminfo`
- [ ] `debugfs -R "ls -l /usr/bin" <rootfs>.ext4` shows `mcsysteminfo`
- [ ] `bitbake -e mcsysteminfo` shows `SYSTEMD_AUTO_ENABLE` as `enable`,
      set by your own layer and not by `meta-sysinfo`
- [ ] `meta-sysinfo` is unmodified:
      `git -C ~/yocto/qemu-x86/third-party/sys-info/meta-sysinfo status`
      reports a clean tree

## Findings

<!-- Leave this section blank. Fill it in after you complete the lab:
     what you measured, what broke, how you diagnosed it, and the fix. -->
