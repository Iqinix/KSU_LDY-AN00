# KernelSU for HONOR Magic8 Pro Air (`LDY-AN00`)

KernelSU-integrated Android 16 GKI (`6.12.58`) `boot` image and build patches for **HONOR Magic8 Pro Air (`LDY-AN00` / MediaTek `MT6993`)**.

> **Made by gemini**

## Status
- Boots into Android (`6.12.58-android16-6-g3a7ac1674240-abogki541502914-4k`)
- KernelSU (`v3.3.1`, version `33000`) active and integrated (`CONFIG_KSU=y`)
- Compatible with stock `vendor_boot`, `vendor_dlkm`, and `odm_dlkm` modules (`CONFIG_SCHED_CLASS_EXT=y`, `CONFIG_CFI_PERMISSIVE=y`, `MODVERSIONS` CRC tolerance)

## Contents
- `patches/0001-sched-ext-without-btf.patch`: Allows `CONFIG_SCHED_CLASS_EXT=y` without `CONFIG_DEBUG_INFO_BTF`, preserving `struct task_struct` ABI alignment (`pid`, `tgid`, `group_leader`, `alloc_lock`) and exporting `__scx_ops_enabled` / `__scx_switched_all` for `cpufreq_sugov_ext.ko`.
- `patches/0002-module-version-crc-bypass.patch`: Allows stock `.ko` modules to load when `gendwarfksyms` CRCs differ between toolchains while keeping `CONFIG_MODVERSIONS=y` and `vermagic` checks intact.
- `config/ksu_6.12.58.config`: Kernel configuration derived from device `/proc/config.gz`.
- `scripts/build_ksu.sh`: Build & packaging script (`lz4 -l -9`, `mkbootimg` v4 with `signature_size=0`, and 64 MB `avbtool` hash footer).

## Flashing
1. Reboot to bootloader (`adb reboot bootloader`).
2. Flash `boot-ldy_an00-ksu.img` from [Releases](https://github.com/Iqinix/KSU_LDY-AN00/releases):
   ```bash
   fastboot flash boot boot-ldy_an00-ksu.img
   fastboot reboot
   ```
3. Install the KernelSU Manager APK (`me.weishu.kernelsu`).

## Credits
- **KernelSU (`v3.3.1`)**: https://github.com/tiann/KernelSU
- **AOSP GKI `6.12.58` Common Kernel**: https://android.googlesource.com/kernel/common
- **Android `mkbootimg` & `avbtool`**: https://android.googlesource.com/platform/system/tools/mkbootimg & `platform/external/avb`
- **HONOR Magic8 Pro Air (`LDY-AN00`)** device configuration & kernel dump
- **Made by gemini**
