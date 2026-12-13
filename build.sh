#!/usr/bin/env bash
# Build mainline kernel for Xiaomi Redmi Note 1 LTE (dior)
# Run this on the Linux machine, from the kernel source root.
set -euo pipefail

ARCH=arm
CROSS=arm-linux-gnueabihf-
JOBS="${JOBS:-$(nproc)}"
KDIR="${KDIR:-$PWD}"

cd "$KDIR"

# 1. Base config (run once, then apply fragment)
make ARCH=$ARCH CROSS_COMPILE=$CROSS msm8226_defconfig
./scripts/kconfig/merge_config.sh -m .config dior.config
make ARCH=$ARCH CROSS_COMPILE=$CROSS olddefconfig

# 2. Build kernel + all DTBs
make ARCH=$ARCH CROSS_COMPILE=$CROSS -j"$JOBS"

# 3. Sanity check the dior DTB
DTB=arch/arm/boot/dts/qcom/qcom-msm8926-redmi-dior.dtb
test -f "$DTB" || { echo "Missing $DTB" >&2; exit 1; }
dtc -I dtb -O dts -o /tmp/dior-check.dts "$DTB"
grep -q 'xiaomi,dior' /tmp/dior-check.dts || { echo "DTB model mismatch" >&2; exit 1; }

echo "Build OK:"
echo "  zImage: $KDIR/arch/arm/boot/zImage"
echo "  dtb:    $KDIR/$DTB"
