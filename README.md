# t70pro-widevine

Widevine DRM for Firefox on Linux arm64, for the T70 Pro's Ubuntu Touch and
any other arm64 Linux with Firefox.

Mozilla offers no Widevine module to Firefox on Linux arm64 (its update
server answers with nothing), so DRM video fails; Netflix reports F7701-1003.
Google publishes the module for Chromium and Chrome on Linux arm64 through
its component updater (component `oimompecagnajdejgnnjijobebaeigek`). This
tool fetches that same package:

```
t70pro-widevine install      # shows Google's licence for the module, then installs
t70pro-widevine status
t70pro-widevine update       # what the daily user timer runs
t70pro-widevine remove
```

What it does:

- Asks `update.googleapis.com` as Chromium on Linux arm64 does (Omaha
  protocol 3.1) and downloads the CRX3 over HTTPS.
- Checks the size and SHA-256 from that answer, then the CRX3 header: the
  signed crx_id must be the Widevine component's, a SHA256-with-RSA proof's
  public key must hash to it, and its signature over the archive must
  verify (`openssl dgst`). A tampered or wrong file is refused.
- Keeps the module in `~/.local/share/t70pro-widevine/<version>/` and copies
  `libwidevinecdm.so` and `manifest.json` into `gmp-widevinecdm/<version>/`
  of each Firefox profile (snap `~/snap/firefox/common/.mozilla/firefox`,
  Flatpak `~/.var/app/org.mozilla.firefox/.mozilla/firefox`, native
  `~/.mozilla/firefox`), where Firefox keeps the plugins it downloads, with
  the `media.gmp-widevinecdm.*` and `media.eme.*` prefs in a marked block of
  the profile's `user.js`. Restart Firefox afterwards.
- The daily user timer (only once installed) fetches newer versions and
  covers profiles made later. `remove` takes the files and the `user.js`
  block away again.

Nothing runs as root. The module is Google's proprietary software and is
not part of this package; installing it means accepting its licence.
Chromium (snap) fetches the same module by itself and needs none of this.
Widevine here is L3 (software): services that need L1 hardware decryption
cap the resolution (Netflix plays up to 720p in Firefox on Linux).

Asahi Linux's widevine-installer did this from ChromeOS images, which
needed binary fixes; the Linux arm64 build Google now publishes needs none
(it requires only glibc 2.17).
