# mesa-vulkan-panvk-v9

Debian packaging (only `debian/`) that builds **PanVK**, Mesa's Vulkan
driver for Mali, from a Mesa tree given at build time, and installs only the
driver:

| File | |
|---|---|
| `/usr/lib/<multiarch>/mesa-vulkan-panvk-v9/libvulkan_panfrost.so` | the driver (PanVK for every Mali generation Mesa builds, with the Valhall v9 job-manager series) |
| `/usr/share/mesa-vulkan-panvk-v9/icd.d/panfrost_icd.aarch64.json` | its loader manifest |
| `/usr/share/mesa-vulkan-panvk-v9/drirc.d/` | its driconf defaults (read from there, Mesa's `DATADIR`) |

The system's Mesa stays as it is: OpenGL, EGL and GBM come from it (the
distribution's, or `mesa-gl-v9` built from the same Mesa tree), and its
own Vulkan drivers from `mesa-vulkan-drivers`. No file is shared with
those packages.

## Why outside the loader's search path

The manifest is not in `/usr/share/vulkan/icd.d`, so the Vulkan loader
never loads this driver unless asked:

    VK_DRIVER_FILES=/usr/share/mesa-vulkan-panvk-v9/icd.d/panfrost_icd.aarch64.json \
    PAN_I_WANT_A_BROKEN_VULKAN_DRIVER=1 vulkaninfo --summary

(`VK_ADD_DRIVER_FILES` adds it to the others instead.) A system that also
runs a different GPU stack (on Halium devices, Android's kernel driver and
libhybris) decides per boot whether to expose it. PanVK on Valhall v9 is
not a conformant Vulkan implementation and wants
`PAN_I_WANT_A_BROKEN_VULKAN_DRIVER=1`.

## Building

The Mesa tree comes from elsewhere, so one packaging serves any Mesa
revision: copy `debian/` into the tree, run `debian/set-version` there
(the version is Mesa's, the commit's time and name, and this packaging's
revision: `27.0.0~devel+git<YYYYmmddHHMMSS>.<12-digit commit>+p<revision>`,
the time in UTC), then `dpkg-buildpackage -b`. Rust code, Kraid among it,
is built at opt-level 2, C and C++ with the distribution's flags (`-O2`).

The build fetches what Ubuntu 26.04 lacks through Mesa's Meson wraps
(wayland-protocols 1.50 and the Rust crates of Kraid, the Valhall
compiler), each checked against the hash in its wrap, so it needs network
access. LLVM, Clang, libclc and the SPIR-V translator (21) are used at build
time only, to compile Mesa's OpenCL C kernels; the driver does not link
them. Assertions are on: a broken invariant in the v9 code stops the
program where it breaks.
