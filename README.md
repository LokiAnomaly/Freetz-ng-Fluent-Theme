# Freetz-NG Fluent Theme

A Fluent-inspired skin for the Freetz-NG web interface: left sidebar,
card surfaces, light/dark via `prefers-color-scheme`, and an off-canvas
drawer on small screens.

![Desktop, dark mode](screenshots/desktop-dark-status.png)

![Mobile, drawer open](screenshots/mobile-drawer-status.png)

More screenshots: [narrow light status](screenshots/narrow-light-status.png),
[narrow light mod info](screenshots/narrow-light-mod-info.png),
[drawer on FOS UI-Modules](screenshots/mobile-drawer-fos-ui-modules.png).

## Install

This repository is an overlay for a Freetz-NG source tree. It does not
build firmware by itself.

1. Copy the theme files into your Freetz-NG checkout:

   ```bash
   cp -r make/pkgs/mod/files/root/usr/share/skin/fluent  <freetz-ng>/make/pkgs/mod/files/root/usr/share/skin/
   cp -r make/pkgs/mod/files/root/usr/share/style/fluent <freetz-ng>/make/pkgs/mod/files/root/usr/share/style/
   ```

2. From the Freetz-NG repository root, register the skin:

   ```bash
   cp scripts/add-fluent-skin-config.sh .
   ./add-fluent-skin-config.sh --dry-run   # preview first (optional)
   ./add-fluent-skin-config.sh
   ```

   The script patches `make/pkgs/mod/mod.mk` (packaging exclusion) and
   `config/ui/freetz.in` (the `FREETZ_SKIN_fluent` Kconfig option and
   the "at least one skin" warning). It is idempotent and keeps `.bak`
   backups. It does **not** copy the theme files -- step 1 is separate.

3. Enable it and build:

   ```bash
   make menuconfig   # Web Interface -> Freetz skins -> fluent
   make
   ```

4. After flashing, open the WebIF (port 81), pick `fluent` as the skin,
   and reload.

## Layout and breakpoints

| Viewport        | Layout                                        |
| --------------- | --------------------------------------------- |
| > 1100px        | 248px sidebar, 24px gap/padding              |
| 851-1100px      | 216px sidebar, 16px gap/padding              |
| <= 850px        | Fluid; sidebar becomes an off-canvas drawer   |

`skin.sh` reserves `sidebar + gap + horizontal padding` (264px or 320px)
so CGI content keeps its requested `_cgi_width` on wide screens. The
stylesheet caps the page at 1600px.

## Repository layout

```
make/pkgs/mod/files/root/usr/share/
    skin/fluent/skin.sh     markup + page frame (sourced by CGIs)
    style/fluent/base.css   all styling (design tokens, components)
scripts/add-fluent-skin-config.sh   patches a Freetz-NG tree
tests/test_installer.py             installer regression tests
screenshots/                        captures from a real build
```

The `make/pkgs/...` path mirrors the Freetz-NG tree on purpose, so the
copy in step 1 cannot drift from where the build expects the files.

## Troubleshooting

- **Script fails on a fresh tree:** it anchors on the `phoenix` skin
  entry. If your Freetz-NG checkout has no `phoenix` entry, the script
  aborts without writing anything; add the entries by hand or track
  upstream. Run with `--dry-run` first to see the intended patch.
- **Theme files missing from the image:** check that `fluent` is enabled
  in `menuconfig` and that the `mod.mk` exclusion was added.
- **Old look after flashing:** clear the browser cache; the skin is a
  plain stylesheet loaded from `/style/fluent/base.css`.

## Development

```bash
python3 -m unittest discover -s tests -v   # needs bash + python3
```

## Credits and license

Visual design inspired by the OpenWrt LuCI Fluent theme
(<https://github.com/LazuliKao/luci-theme-fluent>). Licensed under
Apache-2.0; see [LICENSE](LICENSE). Keep upstream attribution notices
when adapting code or assets.
