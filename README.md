# ubuntu-touch-apps

Each directory is one Debian source package (or packaging) with its own
`debian/` and its own history (`git log -- <directory>`); build one inside
its directory. Upstream changes come in with
`git subtree pull --prefix=<directory> <upstream> <branch>`.

| Directory | From |
|---|---|
| `lomiri-appimage/` | t70-pro-multi-os/lomiri-appimage (archived) |
| `widevine-arm64/` | t70-pro-multi-os/widevine-arm64 (archived) |
| `hybris-vulkan/` | t70-pro-multi-os/hybris-vulkan (archived) |
| `mesa-vulkan-panvk-v9/` | made here: packaging only (`debian/`), laid over a t70-pro-multi-os/mesa tree at build time |
| `mesa-gl-v9/` | made here: packaging only (`debian/`), laid over a t70-pro-multi-os/mesa tree at build time |
