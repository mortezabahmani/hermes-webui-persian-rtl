# Persian RTL for Hermes WebUI

[English](README.md) · [فارسی](README.fa.md)

RTL layout for Hermes WebUI chat messages and the composer, with self-hosted
Vazirmatn. Built for Persian; Arabic and Hebrew text work the same way.

WebUI's built-in "Right-to-left chat layout" mode flips the whole chat row,
but it never adapted list spacing, blockquote edges, or Markdown table
direction. In practice that meant clipped bullets, quotes stuck on the
wrong edge, and technical tables reading backwards. This extension fixes
the block geometry and adds a self-hosted font, without touching the rest
of the interface.

## Screenshots

Synthetic fixture (static HTML + the real WebUI stylesheet); no conversation
data.

**Desktop — before**

![Before, desktop: bullets clipped, blockquote on the left, reversed table](docs/screenshots/persian-rtl-before-desktop.png)

**Desktop — after**

![After, desktop: right-side bullets including nested list, right blockquote, LTR table](docs/screenshots/persian-rtl-after-desktop.png)

**Narrow (390px) — before → after**

![Before at 390px](docs/screenshots/persian-rtl-before-narrow.png)
![After at 390px](docs/screenshots/persian-rtl-after-narrow.png)

## Requirements

- A Hermes WebUI install with extension support (Settings → Extensions).
- For the installer: `bash`, `curl`, `tar`, `python3`. No build step.

## Install

One-liner (downloads this repo; nothing to clone):

```bash
curl -fsSL https://raw.githubusercontent.com/mortezabahmani/hermes-webui-persian-rtl/main/install.sh | bash
```

Or from a clone:

```bash
git clone https://github.com/mortezabahmani/hermes-webui-persian-rtl.git
cd hermes-webui-persian-rtl
./install.sh
```

The installer copies `extension/` into your WebUI state dir
(`~/.hermes/webui/extensions/persian-rtl`), registers it in
`extension-install-manifest.json` exactly like a gallery install, and makes
sure it is not stuck in the disabled list. It auto-detects the state dir;
on a server run as the WebUI service user (commonly `hermes`), or override
with `--state-dir DIR` (and `--extensions-dir DIR` if you use
`HERMES_WEBUI_EXTENSION_DIR`).

Then, in WebUI:

1. **Settings → Preferences → Right-to-left chat layout**: turn it on. This
   built-in toggle is what activates the RTL rules; the extension does not
   add its own switch. Turning it off again restores the original `dir`
   values this extension overwrote on chat blocks and the composer;
   turning it back on reclassifies them.
2. Hard-reload the page once (**Cmd+Shift+R** / **Ctrl+Shift+R**).
3. Check **Settings → Extensions**: "Persian RTL (Vazirmatn)" should show as
   enabled.

Useful installer commands:

```bash
./install.sh status                                      # what is installed, where, which font
./install.sh --dry-run                                   # preview an install
./install.sh --restart                                   # also restart hermes-webui (systemd)
./install.sh                                           # update: re-running reinstalls the latest
```

## Uninstall

```bash
./install.sh uninstall
```

Files are moved to `<webui-state>/extension-backups/persian-rtl-<timestamp>/`
instead of deleted, and the registration is removed. Delete the backup when
you no longer need it. To delete outright:

```bash
./install.sh uninstall --purge --yes
```

## Font

Bundled: **Vazirmatn** variable font (`extension/assets/fonts/`), under the
SIL Open Font License 1.1 — see `extension/assets/fonts/OFL.txt`. Upstream:
https://github.com/rastikerdar/vazirmatn

Self-hosting matters here: no Google Fonts request, no third-party host, and
the font loads from your own WebUI origin like every other asset.

### Your own licensed font (optional, local only)

If you already license a font — IranSansX is the usual case — you can point
your instance at it without touching this repo:

```bash
./install.sh --font iransansx --iransansx-dir /path/to/fonts
```

The directory needs Regular, Medium, DemiBold (or SemiBold) and Bold TTFs.
The installer copies them into the installed extension and overrides
`--persian-rtl-font`. Re-running the installer later keeps working: if the
TTFs are already in the installed extension, it picks them up from there.

Licensed fonts like IranSansX are not redistributable. Keep them on your own
machine/instance; never commit them to a public repository. That is also
why they are not in this repo.

## How it works

- The extension JavaScript classifies every prose block (paragraphs, list
  items, headings, quotes, table cells) by Persian/Arabic vs Latin letter
  counts and sets `dir` on the block and on `.msg-body`. A Persian sentence
  starting with a Latin term such as `API` therefore stays RTL, and an
  all-English message stays LTR. A heading inside an RTL message that
  carries any Persian/Arabic-range character — for example a Persian
  section number before an English title like «۳. Time Series» — follows
  the message direction so it lines up with its sibling headings.
- CSS mirrors list spacing and blockquote rules to the right, forces
  Markdown tables to LTR so columns like Depth/TVD keep their technical
  order, and isolates code, links, diffs, math and tool output.
- It observes streaming updates with a single debounced `MutationObserver`
  on the document body, so live replies get direction handling as they
  arrive. Watching the body rather than `#chat` matters when the app
  replaces the chat root on a session switch: an observer bound to the old
  node goes silent and every later message stays LTR.
- Chat font comes from `--font-conversation` plus a scoped rule, so skins
  that override `.msg-body` font-family do not win over it. Sidebar,
  settings and workspace panels are untouched.

## Permissions

Extensions run as trusted local code in the WebUI origin. This one
declares, in `extension/extension.json`:

- DOM: reads chat text and sets `dir` attributes; styles chat typography.
- Storage: none. No settings of its own; it rides on the built-in
  `chat-content-rtl` toggle.
- Network: none. Font and assets are self-hosted.
- Sidecar / native host: none.

## Troubleshooting

- **Nothing changed after install.** Turn on Settings → Preferences →
  "Right-to-left chat layout" (the extension alone does not flip the
  page), then hard-reload. Check `./install.sh status` — if it reports
  `installed: no`, the installer wrote to a different state dir than the
  one your WebUI uses; re-run with `--state-dir`.
- **Font looks like a system font.** Open the browser Network tab and check
  that `/extensions/persian-rtl/assets/fonts/Vazirmatn-Variable.ttf`
  returns `200`. A `302`/login redirect usually means the page session
  expired, not a font problem.
- **Bullets on the wrong side.** You are probably on the old
  `vazir-persian-rtl` extension (or none). The installer backs that legacy
  folder up and unregisters it automatically; `--keep-legacy` skips that.
- **Updates.** Re-run `./install.sh`; the previous install is backed up
  under `extension-backups/` first.

## Development

Repository layout:

```text
install.sh          one-file installer (install / uninstall / status)
extension/          gallery-shaped entry (manifest.json, extension.json)
  assets/           persian-rtl.css, persian-rtl.js, fonts/
docs/screenshots/   before/after evidence (synthetic fixture)
```

Smoke-test the installer against a throwaway state dir:

```bash
SB="$(mktemp -d)"; mkdir -p "$SB/state"
./install.sh --state-dir "$SB/state"
./install.sh --state-dir "$SB/state" status
./install.sh --state-dir "$SB/state" uninstall
rm -rf "$SB"
```

## License

Code: MIT (see `LICENSE`). Font: SIL OFL 1.1 (see
`extension/assets/fonts/OFL.txt`).

Unofficial community extension, not affiliated with Hermes WebUI or Nous
Research.
