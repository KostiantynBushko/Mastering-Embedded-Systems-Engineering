#!/usr/bin/env bash
#
# build-distro.sh - build a minimal Linux distribution from scratch.
#
# Produces three artifacts in the output directory:
#
#   bzImage      the kernel image
#   initrd.img   the initial RAM filesystem (busybox + init)
#   rootfs.ext4  the root filesystem image
#
# Usage:
#   build-distro.sh [output-dir]
#
# Environment overrides:
#   KERNEL_VERSION   kernel release to build          (default 7.0)
#   BUSYBOX_VERSION  busybox release to build         (default 1.38.0)
#   JOBS             parallel build jobs             (default nproc)
#   ROOTFS_SIZE_MB   size of the root filesystem      (default 200)
#   ROOT_DEV         root block device of the initramfs (default /dev/sda)
#
# The root filesystem step mounts a loop device and therefore needs root.
# The script uses sudo when it is not running as root already.
#
# ROOT_DEV is the one place the root device is named.
# It has to match the disk QEMU presents: "if=ide" gives /dev/sda,
# "if=virtio" gives /dev/vda.

set -euo pipefail

KERNEL_VERSION="${KERNEL_VERSION:-7.0}"
BUSYBOX_VERSION="${BUSYBOX_VERSION:-1.38.0}"
JOBS="${JOBS:-$(nproc)}"
ROOTFS_SIZE_MB="${ROOTFS_SIZE_MB:-200}"
ROOT_DEV="${ROOT_DEV:-/dev/sda}"

OUT="${1:-$HOME/distro}"
SRC="${OUT}/src"
KERNEL_DIR="${SRC}/linux-${KERNEL_VERSION}"
BUSYBOX_DIR="${SRC}/busybox-${BUSYBOX_VERSION}"
KERNEL_MAJOR="${KERNEL_VERSION%%.*}"

MOUNT_POINT=""

log() {
    printf '\n== %s\n' "$*"
}

die() {
    printf 'error: %s\n' "$*" >&2
    exit 1
}

need() {
    command -v "$1" >/dev/null 2>&1 || die "missing tool: $1"
}

as_root() {
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
    else
        sudo "$@"
    fi
}

cleanup() {
    if [ -n "$MOUNT_POINT" ] && mountpoint -q "$MOUNT_POINT" 2>/dev/null; then
        as_root umount "$MOUNT_POINT" || true
    fi
    [ -n "$MOUNT_POINT" ] && rmdir "$MOUNT_POINT" 2>/dev/null || true
}
trap cleanup EXIT

# fetch <url> <destination> - download once, then reuse the file.
fetch() {
    local url="$1" dest="$2"
    if [ -f "$dest" ]; then
        printf 'cached: %s\n' "$dest"
        return 0
    fi
    printf 'download: %s\n' "$url"
    wget --quiet --show-progress -O "${dest}.part" "$url" || {
        rm -f "${dest}.part"
        die "download failed: $url"
    }
    mv "${dest}.part" "$dest"
}

check_tools() {
    local tool
    # Every tool the script calls, checked before the long kernel build
    # rather than after it.
    for tool in gcc make wget tar cpio gzip find file \
                mkfs.ext4 mount umount mountpoint dd tee mktemp; do
        need "$tool"
    done
    # The root filesystem step needs root; sudo is how a normal user gets it.
    if [ "$(id -u)" -ne 0 ]; then
        need sudo
    fi
}

build_kernel() {
    log "kernel ${KERNEL_VERSION}"

    fetch "https://www.kernel.org/pub/linux/kernel/v${KERNEL_MAJOR}.x/linux-${KERNEL_VERSION}.tar.xz" \
        "${SRC}/linux-${KERNEL_VERSION}.tar.xz"

    if [ ! -d "$KERNEL_DIR" ]; then
        tar -xf "${SRC}/linux-${KERNEL_VERSION}.tar.xz" -C "$SRC"
    fi

    make -C "$KERNEL_DIR" defconfig
    make -C "$KERNEL_DIR" -j"$JOBS"

    local image
    image="$(find "$KERNEL_DIR/arch" -name bzImage -type f | head -1)"
    [ -n "$image" ] || die "bzImage not found under ${KERNEL_DIR}/arch"
    cp "$image" "${OUT}/bzImage"
    printf 'built: %s\n' "${OUT}/bzImage"
}

build_busybox() {
    log "busybox ${BUSYBOX_VERSION}"

    fetch "https://busybox.net/downloads/busybox-${BUSYBOX_VERSION}.tar.bz2" \
        "${SRC}/busybox-${BUSYBOX_VERSION}.tar.bz2"

    if [ ! -d "$BUSYBOX_DIR" ]; then
        tar -xf "${SRC}/busybox-${BUSYBOX_VERSION}.tar.bz2" -C "$SRC"
    fi

    make -C "$BUSYBOX_DIR" defconfig
    # Static linking: the binary must run before any library is mounted.
    sed -i 's/^# CONFIG_STATIC is not set$/CONFIG_STATIC=y/' "${BUSYBOX_DIR}/.config"
    # The tc applet drags in a dependency set a minimal distro has no use for.
    sed -i 's/^CONFIG_TC=y$/# CONFIG_TC is not set/' "${BUSYBOX_DIR}/.config"

    make -C "$BUSYBOX_DIR" -j"$JOBS" busybox
    printf 'built: %s\n' "${BUSYBOX_DIR}/busybox"
}

build_initrd() {
    log "initramfs"

    rm -rf "${OUT}/initrd"
    mkdir -p "${OUT}/initrd/bin" "${OUT}/initrd/dev" "${OUT}/initrd/proc" "${OUT}/initrd/sys"

    cp "${BUSYBOX_DIR}/busybox" "${OUT}/initrd/bin/busybox"

    # One symlink per applet: the binary dispatches on argv[0].
    # "busybox" itself is skipped: it is the real binary, and a symlink
    # from /bin/busybox to /bin/busybox points at itself.
    (
        cd "${OUT}/initrd/bin"
        for prog in $(./busybox --list); do
            if [ "$prog" != busybox ]; then
                ln -sf /bin/busybox "./$prog"
            fi
        done
    )

    cat > "${OUT}/initrd/init" <<'EOF'
#!/bin/sh
mount -t sysfs sysfs /sys
mount -t proc proc /proc
mount -t devtmpfs devtmpfs /dev
sysctl -w kernel.printk="2 4 1 7"

# The root device: the disk the root filesystem lives on.
# It is a constant, not a value read from the kernel command line.
root_dev=@ROOT_DEV@

mkdir -p /newroot
if ! mount -t ext4 "$root_dev" /newroot; then
    echo "cannot mount $root_dev as the root filesystem"
    exec /bin/sh
fi

exec switch_root /newroot /sbin/init
EOF
    # The heredoc above is quoted, so the placeholder is substituted here.
    sed -i "s|@ROOT_DEV@|${ROOT_DEV}|" "${OUT}/initrd/init"
    chmod +x "${OUT}/initrd/init"

    # The file list must be relative, or the archive has no /init.
    (
        cd "${OUT}/initrd"
        find . | cpio -o -H newc | gzip > ../initrd.img
    )
    printf 'built: %s\n' "${OUT}/initrd.img"
}

build_rootfs() {
    log "root filesystem"

    dd if=/dev/zero "of=${OUT}/rootfs.ext4" bs=1M count="$ROOTFS_SIZE_MB" status=none
    as_root mkfs.ext4 -q -L rootfs "${OUT}/rootfs.ext4"

    MOUNT_POINT="$(mktemp -d)"
    as_root mount -o loop "${OUT}/rootfs.ext4" "$MOUNT_POINT"

    as_root mkdir -p "${MOUNT_POINT}"/{bin,sbin,proc,sys,dev,etc,usr/bin,usr/sbin,tmp,root,var}
    as_root mkdir -p "${MOUNT_POINT}/etc/init.d"

    # The full applet symlink farm, including /sbin/init.
    # The install target is chatty; keep its output in a log.
    as_root make -C "$BUSYBOX_DIR" install CONFIG_PREFIX="$MOUNT_POINT" \
        > "${OUT}/busybox-install.log" 2>&1 \
        || { cat "${OUT}/busybox-install.log"; die "busybox install failed"; }

    as_root tee "${MOUNT_POINT}/etc/passwd" >/dev/null <<'EOF'
root:x:0:0:root:/root:/bin/sh
EOF

    as_root tee "${MOUNT_POINT}/etc/group" >/dev/null <<'EOF'
root:x:0:
EOF

    as_root tee "${MOUNT_POINT}/etc/fstab" >/dev/null <<'EOF'
proc     /proc     proc     defaults   0 0
sysfs    /sys      sysfs    defaults   0 0
devtmpfs /dev      devtmpfs defaults   0 0
EOF

    as_root tee "${MOUNT_POINT}/etc/inittab" >/dev/null <<'EOF'
::sysinit:/etc/init.d/rcS
::askfirst:-/bin/sh
::ctrlaltdel:/sbin/reboot
::shutdown:/bin/umount -a -r
EOF

    as_root tee "${MOUNT_POINT}/etc/init.d/rcS" >/dev/null <<'EOF'
#!/bin/sh
mount -t proc proc /proc
mount -t sysfs sysfs /sys
mount -t devtmpfs devtmpfs /dev
hostname mini-distro
EOF
    as_root chmod +x "${MOUNT_POINT}/etc/init.d/rcS"

    as_root umount "$MOUNT_POINT"
    rmdir "$MOUNT_POINT" 2>/dev/null || true
    MOUNT_POINT=""

    printf 'built: %s\n' "${OUT}/rootfs.ext4"
}

main() {
    check_tools
    mkdir -p "$SRC"

    build_kernel
    build_busybox
    build_initrd
    build_rootfs

    log "artifacts"
    ls -lh "${OUT}/bzImage" "${OUT}/initrd.img" "${OUT}/rootfs.ext4"

    cat <<EOF

Boot it with:

  qemu-system-x86_64 \\
    -kernel ${OUT}/bzImage \\
    -initrd ${OUT}/initrd.img \\
    -drive file=${OUT}/rootfs.ext4,format=raw,if=ide \\
    -m 512 -nographic \\
    -append 'console=ttyS0 root=${ROOT_DEV} rw init=/sbin/init'
EOF
}

# Run the build when executed, but allow the functions to be sourced for
# testing.
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
    main "$@"
fi
