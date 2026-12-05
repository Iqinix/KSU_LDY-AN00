#!/bin/bash
set -euo pipefail
export PATH="/home/iqinix/llvm19_bin:$PATH"
export PKG_CONFIG_PATH="/home/iqinix/llvm19/usr/lib/x86_64-linux-gnu/pkgconfig"
export LOCALVERSION=""

SCRATCH="/mnt/c/Users/Iqinix/.gemini/antigravity/brain/3c19626c-78d6-4ba2-b1c9-64264c7c53b7/scratch"
KDIR="/home/iqinix/kernel_612/common"
AVBTOOL="/home/iqinix/twrp/external/avb/avbtool.py"
KEY="/home/iqinix/twrp/external/avb/test/data/testkey_rsa4096.pem"

cd "$KDIR"
./scripts/config --disable DEBUG_INFO_BTF --disable DEBUG_INFO_BTF_MODULES --enable SCHED_CLASS_EXT --enable KSU --enable CFI_PERMISSIVE

MAKE_ARGS=(
  ARCH=arm64
  LLVM=1
  LLVM_IAS=1
  HOSTCC=gcc
  HOSTCXX=g++
  HOSTLD=ld
  "HOSTCFLAGS=-I/home/iqinix/llvm19/usr/include -Wno-discarded-qualifiers"
  "HOSTLDFLAGS=-L/home/iqinix/llvm19/usr/lib/x86_64-linux-gnu"
)

yes "" | make "${MAKE_ARGS[@]}" olddefconfig >/dev/null 2>&1 || make "${MAKE_ARGS[@]}" olddefconfig </dev/null
make -j$(nproc) "${MAKE_ARGS[@]}" Image </dev/null

echo "=== Verify task_struct offsets via pahole ==="
pahole -C task_struct "$KDIR/vmlinux" | grep -E "^\s+.*(pid|tgid|group_leader|comm|alloc_lock|stack_canary);" | head -n 15

echo "=== Verify UTS_RELEASE ==="
cat "$KDIR/include/generated/utsrelease.h"

cp "$KDIR/arch/arm64/boot/Image" "$SCRATCH/Image-6.12.58-ksu"
lz4 -f -l -9 "$KDIR/arch/arm64/boot/Image" /tmp/Image-ksu.lz4
: > /tmp/empty_ramdisk
python3 /home/iqinix/twrp/system/tools/mkbootimg/mkbootimg.py \
  --header_version 4 \
  --cmdline '' \
  --kernel /tmp/Image-ksu.lz4 \
  --ramdisk /tmp/empty_ramdisk \
  -o /tmp/boot-ksu-raw.img

python3 - <<'PY'
import struct
with open("/tmp/boot-ksu-raw.img", "rb") as f:
    data = bytearray(f.read())
sig_size = struct.unpack_from("<I", data, 1580)[0]
if sig_size == 4096 and data[-4096:] == b"\x00" * 4096:
    struct.pack_into("<I", data, 1580, 0)
    data = data[:-4096]
with open("/mnt/c/Users/Iqinix/.gemini/antigravity/brain/3c19626c-78d6-4ba2-b1c9-64264c7c53b7/scratch/boot-ldy_an00-ksu.img", "wb") as f:
    f.write(data)
PY

python3 "$AVBTOOL" add_hash_footer \
    --image "$SCRATCH/boot-ldy_an00-ksu.img" \
    --partition_name boot \
    --partition_size 67108864 \
    --algorithm SHA256_RSA4096 \
    --key "$KEY" \
    --rollback_index 0 \
    --flags 0

ls -l "$SCRATCH/boot-ldy_an00-ksu.img"
sha256sum "$SCRATCH/boot-ldy_an00-ksu.img"
