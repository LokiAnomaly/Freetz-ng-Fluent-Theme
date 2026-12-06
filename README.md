# Freetz-NG Fluent Theme
## Installation and Maintenance

This guide covers integrating the Fluent-inspired skin into a Freetz-NG source tree, building it, and enabling it in the WebIF.

### 1. Repository layout

The theme uses two files in the Freetz-NG source tree:

```text
make/pkgs/mod/files/root/
├── usr/share/skin/fluent/
│   └── skin.sh
└── usr/share/style/fluent/
    └── base.css
```

The theme configuration is automated by a script located in the root of the Freetz-NG repository:

```text
add-fluent-skin-config.sh
```

### 2. Install the theme files

Copy the latest theme files into the corresponding source directories:

```bash
mkdir -p make/pkgs/mod/files/root/usr/share/skin/fluent
mkdir -p make/pkgs/mod/files/root/usr/share/style/fluent
```

Copy:

- `skin.sh` → `make/pkgs/mod/files/root/usr/share/skin/fluent/skin.sh`
- `base.css` → `make/pkgs/mod/files/root/usr/share/style/fluent/base.css`

Make sure the files are the latest versions from the theme repository.

### 3. Apply the configuration changes

The repository includes:

```textmin-width: calc(${_cgi_width}px + 314px);
add-fluent-skin-config.sh
```

Run it from the Freetz-NG repository root:

```bash
chmod +x add-fluent-skin-config.sh
./add-fluent-skin-config.sh
```

The script automatically updates two files:

**`make/pkgs/mod/mod.mk`**
- Adds the Fluent skin packaging exclusion rule.
- Ensures Fluent assets are excluded when the skin is not enabled.

**`config/ui/freetz.in`**
- Adds the `FREETZ_SKIN_fluent` Kconfig option.
- Adds Fluent to the condition that checks whether at least one skin is selected.

The script is designed to be idempotent: existing entries are detected rather than duplicated. It also creates `.bak` backups before modifying files.

Check the output for errors and verify the resulting entries:

```bash
grep -n 'FREETZ_SKIN_fluent' \
    make/pkgs/mod/mod.mk \
    config/ui/freetz.in
```

### 4. Configure the build

Open the configuration menu:

```bash
make menuconfig
```

Navigate to:

```text
Web Interface
  └── Freetz skins
       └── fluent
```

Enable `fluent`.

You can leave other skins enabled or disable them to reduce image size. The Fluent skin is packaged when `FREETZ_SKIN_fluent` is enabled.

### 5. Build Freetz-NG

Build the firmware as usual:

```bash
make
```

After the build, verify that the generated filesystem contains:

```text
usr/share/skin/fluent/skin.sh
usr/share/style/fluent/base.css
```

If either file is missing, check the Kconfig selection and packaging rules.

### 6. Enable Fluent in the WebIF

After flashing the firmware and opening the Freetz WebIF on port 81:

1. Open the WebIF configuration.
2. Find the skin selection.
3. Select `fluent`.
4. Save the settings and reload the interface.

The skin selector is populated dynamically from the installed skin directories.

The Fluent theme supports both light and dark appearances through the browser's `prefers-color-scheme` setting.

### 7. Layout and responsive behavior

The layout consists of:

- A fixed-width left sidebar on desktop.
- A flexible main content area.
- A compact header with a navigation toggle.
- An off-canvas navigation drawer on smaller screens.
- Responsive tables and content sections.

The desktop minimum-width calculation in `skin.sh` is:

```css
min-width: calc(${_cgi_width}px + 320px);
```

The additional 320 pixels account for the sidebar, spacing and horizontal container padding:

- Sidebar: 248px
- Gap: 24px
- Horizontal padding: 48px

This preserves the requested CGI content width without allowing the sidebar to compress the main content.

Below 851px, the layout becomes fluid and the sidebar switches to a drawer.

### 8. Maintenance

When updating the theme:

- Replace `skin.sh` and `base.css` with the latest versions.
- Keep `add-fluent-skin-config.sh` in the Freetz-NG repository root.
- Run the configuration script again if necessary; existing entries will be detected.
- Rebuild the firmware.
- Verify both theme files in the generated filesystem.

Do not manually duplicate the Fluent entries in `mod.mk` or `freetz.in` when the script has already applied them.

### 9. Source and licensing

Theme repository:

https://github.com/LokiAnomaly/Freetz-ng-Fluent-Theme

The visual design is inspired by the OpenWrt LuCI Fluent theme:

https://github.com/LazuliKao/luci-theme-fluent

Preserve applicable upstream license and attribution notices when adapting upstream code or assets.
