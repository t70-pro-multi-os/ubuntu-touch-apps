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
| `libertine/` | t70-pro-multi-os/libertine (archived) |
| `lomiri-filemanager-app/` | t70-pro-multi-os/lomiri-filemanager-app (archived) |
