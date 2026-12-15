# Persian RTL (Vazirmatn)

RTL layout for Hermes WebUI chat messages and the composer. Built for
Persian, but the same rules work for Arabic and Hebrew text.

## What it does

- Turns on right-to-left alignment for chat prose and the composer input.
- Decides direction **per block** (paragraph, list item, heading, quote,
  table cell) from the Persian/Arabic vs Latin letter ratio, so a Persian
  sentence that starts with a Latin term such as `API` still reads RTL.
  A heading inside an RTL message follows the message direction when it
  contains any Persian/Arabic-range character, for example a Persian
  section number before an English title.
- Watches the page for streamed updates and reclassifies after the chat
  root is replaced on a session switch, so later messages don't stay
  stuck LTR.
- Keeps list markers and blockquote rules on the right.
- Forces Markdown tables to LTR so technical columns keep their order.
- Keeps code blocks, inline code, diffs, math and tool output LTR.
- Sets the chat font to self-hosted Vazirmatn. No font CDN, no network calls.

It only touches the chat area. The sidebar, settings and workspace panels
stay as they are.

## Install

From the repository root:

```bash
./install.sh
```

Or one-liner (downloads this repo, no git needed):

```bash
curl -fsSL https://raw.githubusercontent.com/mortezabahmani/hermes-webui-persian-rtl/main/install.sh | bash
```

Then in WebUI: **Settings → Preferences → Right-to-left chat layout** on,
and hard-reload the page once.

## Font

Vazirmatn is bundled in `assets/fonts/` under the SIL Open Font License 1.1
(see `assets/fonts/OFL.txt`). Original project:
https://github.com/rastikerdar/vazirmatn

### Using your own local font instead

If you already license a font (for example IranSansX) and want it on your
own instance only:

```bash
./install.sh --font iransansx --iransansx-dir /path/to/fonts
```

The directory must contain Regular, Medium, DemiBold (or SemiBold) and Bold
TTFs. The installer copies them into the installed extension and overrides
`--persian-rtl-font`. Licensed fonts stay on your machine — never commit
them to a public repository.

## Uninstall

```bash
./install.sh uninstall
```

The folder is moved to `<webui-state>/extension-backups/` instead of being
deleted, so you can restore it. Add `--purge --yes` to delete it outright.

## Permissions

- DOM: sets `dir` attributes on chat blocks and styles chat typography.
- Storage: none. No settings of its own; it rides on the built-in
  `chat-content-rtl` toggle. Turning that toggle off also stops the
  extension: its CSS is scoped under the toggle class and the script
  restores the original `dir` attribute state on elements it changed.
  Turning it back on reclassifies the chat.
- Network: none. All assets are served from the WebUI origin.
- Sidecar/native host: none.

## License

Code: MIT (see `../LICENSE`). Font: SIL OFL 1.1 (see `assets/fonts/OFL.txt`).
