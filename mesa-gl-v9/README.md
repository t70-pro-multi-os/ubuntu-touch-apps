# mesa-gl-v9

Debian packaging (only `debian/`) that builds Mesa's OpenGL, OpenGL ES,
EGL, GLX and GBM from a Mesa tree given at build time: the tree
`mesa-vulkan-panvk-v9` is built from, with the Valhall v9 work (Mali-G57
and its relatives on the panfrost kernel driver). A build profile chooses
one of two ways to install it: in place of the distribution's Mesa
(default), or beside it.

The drivers:

| Driver | For |
|---|---|
| panfrost | Mali GPUs (panfrost and panthor kernel drivers); with kmsro, which pairs a display-only DRM device such as `mediatek-drm` with the GPU's render node |
| llvmpipe, softpipe | the CPU, where no GPU driver takes the device |
| virgl | virtio-gpu in virtual machines; without 3D on the host Mesa falls back to llvmpipe on that device |
| zink | OpenGL on a Vulkan driver |

The window systems are X11 (GLX and EGL), Wayland, GBM and surfaceless;
the APIs OpenGL ES 1.1, 2.0 and later, and desktop OpenGL. Programs reach
OpenGL ES 1.1 through libglvnd's `libGLESv1_CM.so.1` (package `libgles1`),
OpenGL ES 2.0 and later through its `libGLESv2.so.2`. Assertions are off,
as in Ubuntu's Mesa: a failed assertion ends the program that hits it, and
every program that draws loads these libraries.

## In place of the distribution's Mesa

Without build profiles the binary packages carry the names and paths of
Ubuntu's:

| Package | Files |
|---|---|
| `mesa-libgallium` | `libgallium-<version>.so`: the drivers and what the frontends share |
| `libgbm1` | `libgbm.so.1`, its DRI backend `gbm/dri_gbm.so` |
| `libgbm-dev` | `gbm.h`, `gbm_backend_abi.h`, `libgbm.so`, `gbm.pc` |
| `libegl-mesa0` | `libEGL_mesa.so.0`, `/usr/share/glvnd/egl_vendor.d/50_mesa.json` |
| `libgl1-mesa-dri` | `dri/<name>_dri.so` (the names X servers look up for GLX: one stub), `/usr/share/drirc.d/` |
| `libglx-mesa0` | `libGLX_mesa.so.0`, `libGLX_indirect.so.0` |

These are one build. libgallium is named after the package version (the
build writes it into the tree's `VERSION`, as Ubuntu's does), the
frontends link that name, and the packages depend on one another with
`= ${binary:Version}`, as Ubuntu's do: apt replaces all of them together
or none. `libgbm-dev` is part of the set because Ubuntu's depends on its
own `libgbm1` exactly.

The other packages of Ubuntu's Mesa source stay as they are, as none of
them depends on a particular build of these: `mesa-vulkan-drivers`,
`mesa-opencl-icd`, `mesa-teflon-delegate`, `mesa-drm-shim`, and the headers
of `mesa-common-dev` and `libegl1-mesa-dev`. The dispatch libraries
(`libEGL.so.1`, `libGLESv2.so.2`, `libGL.so.1`, `libGLX.so.0`,
`libOpenGL.so.0`) are libglvnd's and load the vendor libraries above.

Differences from Ubuntu's build of the same packages:

- Only the drivers above. The `_dri.so` names of other drivers (radeonsi,
  iris, nouveau, freedreno, etnaviv, lima, v3d, vc4, asahi, tegra, d3d12
  and more) go away with the upgrade; the kmsro names (`mediatek_dri.so`
  among them), `panfrost_dri.so`, `panthor_dri.so`, `swrast_dri.so`,
  `kms_swrast_dri.so`, `virtio_gpu_dri.so` and `zink_dri.so` stay.
- No VA-API drivers, so `mesa-libgallium` does not provide `va-driver`,
  `mesa-va-drivers` or `mesa-vdpau-drivers`: none of these drivers decodes
  video on the Mali GPU. It still provides `libglapi-mesa` (the GL
  dispatch table is part of libgallium).
- OpenGL ES 1.1 is built in; Ubuntu builds its Mesa without it.
- `mesa-libgallium` depends on `libvulkan1`, for zink, which loads the
  Vulkan loader at run time; Ubuntu puts that dependency on
  `libgl1-mesa-dri`.

### Versions and apt

`debian/set-version` makes the version from Mesa's own, the time (UTC, to
the second) and name of the Mesa commit and this packaging's revision:
`27.0.0~devel+git<YYYYmmddHHMMSS>.<12-digit commit>+p<revision>`. It sorts
above Ubuntu 26.04's Mesa (26.0.x), so an installed system's apt never goes
back to the archive's build by itself. When the archive has a Mesa of a
higher version (a later release backported to the LTS), apt replaces those
of these packages that are installed, together, on an upgrade. An image
built from a local repository of these packages pinned above 1000 gets them
whatever version the archives have.

### What loads these libraries

On a Halium device, where libhybris drives Android's GPU driver:

- EGL goes through libglvnd, which loads every vendor library it lists when
  a program first uses EGL: every EGL program loads `libEGL_mesa.so.0` and
  libgallium. libglvnd asks libhybris' EGL first (`10_libhybris.json`
  before `50_mesa.json`) and Mesa only for a display that libhybris' EGL
  does not give. While Android's kernel driver holds the Mali GPU, Mesa
  has no GPU device and draws on the CPU (llvmpipe), as Ubuntu's Mesa
  does. Where the panfrost kernel driver drives the GPU instead, a session
  that names `50_mesa.json` in `__EGL_VENDOR_LIBRARY_FILENAMES` gets
  panfrost, through kmsro on the display's DRM device.
- GLX (X11 programs under Xwayland) is `libGLX_mesa.so.0`: zink on a
  Vulkan driver when Mesa picks it (for instance with `LIBGL_KOPPER_DRI2=1`
  on libhybris' Vulkan wrapper ICD), llvmpipe otherwise.
- `libgbm.so.1` is linked by Xwayland, Mir's KMS platforms, Qt's eglfs KMS
  support, QtWebEngine, SDL 3, GStreamer's GL library, kmscube, glmark2's
  DRM flavour and vkmark. Its interface is libgbm's stable one; it opens a
  Mesa driver only for a DRM device a program hands it.
- libhybris, its EGL and Vulkan libraries and Android's drivers link none
  of these packages.

## Beside the distribution's Mesa: `pkg.mesa-gl-v9.optin`

    DEB_BUILD_PROFILES=pkg.mesa-gl-v9.optin dpkg-buildpackage -b

builds only `mesa-gl-v9-optin`: the same libraries, built for
`/usr/lib/<multiarch>/mesa-gl-v9` (GBM backend in `gbm/`, the X server
stubs in `dri/`) and `/usr/share/mesa-gl-v9` (driconf, an EGL vendor file
that names `libEGL_mesa.so.0` by its full path). The distribution's Mesa
stays the system's. A program uses this build only with the variables of
`/usr/share/mesa-gl-v9/env` in its environment:

    env $(cat /usr/share/mesa-gl-v9/env) eglinfo -B

| Variable | Why |
|---|---|
| `LD_LIBRARY_PATH` | `libgbm.so.1` (programs link it themselves, and its DRI backend and EGL's GBM platform have to be of one build), libgallium and `libGLX_mesa.so.0` come from this directory; it replaces the program's own `LD_LIBRARY_PATH` |
| `__EGL_VENDOR_LIBRARY_FILENAMES` | this build's EGL vendor library is the only one (libhybris' is not tried) |
| `LIBGL_DRIVERS_PATH` | an X server started with it finds this build's `_dri.so` stubs |

A program that has the vendor file but not the library path finds no
libgallium of this build and gets no Mesa EGL, rather than a mix of two
builds. The two ways are alternatives: `mesa-gl-v9-optin` is not made to be
installed together with this tree's replacement packages.

## Building

The Mesa tree comes from elsewhere, so one packaging serves any Mesa
revision: copy `debian/` into the tree (a git checkout), run
`debian/set-version` there, then `dpkg-buildpackage -b` (with
`DEB_BUILD_PROFILES` for the second way).

The build fetches what Ubuntu 26.04 lacks through Mesa's Meson wraps
(wayland-protocols 1.50 and the Rust crates of Kraid, the Valhall
compiler), each checked against the hash in its wrap, so it needs network
access. LLVM 21 serves twice: llvmpipe's JIT links `libLLVM` (shared:
`libllvm21` at run time), and Clang, libclc and the SPIR-V translator
compile Mesa's OpenCL C kernels at build time only. Kraid needs Rust 1.85
or later and bindgen. Rust code, Kraid among it, is built at opt-level 2,
C and C++ with the distribution's flags (`-O2`).

Kraid compiles the vertex, fragment, compute and internal shaders for
Valhall (v9 and later) in this tree. `PAN_USE_KRAID` chooses per stage at
run time: a comma-separated list of `vs`, `fs`, `cs`, `internal` or `all`;
any other value (`none`) leaves every stage to the C compiler.
