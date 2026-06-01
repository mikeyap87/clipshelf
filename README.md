# ClipShelf

ClipShelf is a local-first macOS clipboard history and text replacement app.

It is designed for reusable long text that is too large or too awkward for Apple Text Replacement. You can save clipboard history, delete what you do not need, turn copied text into snippets, and type shortcuts like `;proposal` to expand into long saved text.

## What Works In This First Version

- Saves copied text, links, images, and file references while the app is running.
- Lets you search clipboard history.
- Lets you delete one item or clear all history.
- Lets you pin useful clipboard items.
- Remembers split-pane widths after you resize Clipboard, Snippets, or Pinned Items.
- Lets you drag clipboard items and snippets to reorder them.
- Lets you create snippets manually.
- Lets you create snippets from copied text.
- Watches for typed snippet triggers and attempts automatic replacement.
- Restores your previous clipboard after a snippet expands, so the snippet text does not permanently replace what you had copied.
- Gives new clipboard items smarter titles and lets you rename them manually.
- Uses local on-device text recognition to try naming copied screenshots/images when text is visible.
- Exports and imports local snippet backups.
- Includes a Help section with a setup checklist and short explanations for Clipboard, Snippets, Pinned Items, and Privacy.
- Lets you pause clipboard capture.
- Skips obvious passwords, tokens, API keys, and credit-card-like text by default.
- Keeps data local under `~/Library/Application Support/ClipShelf`.

## Mac Permissions

Automatic text replacement requires macOS privacy permissions. Open ClipShelf, go to Settings, and use **Request Mac Permissions**. You may need to allow ClipShelf under:

- System Settings -> Privacy & Security -> Accessibility
- System Settings -> Privacy & Security -> Input Monitoring

Clipboard history works with fewer permissions, but automatic typed replacement will not work globally until macOS allows the app to watch typing and paste replacement text.

The Settings screen shows both permission states separately. Input Monitoring lets ClipShelf see typed shortcuts such as `;batch`; Accessibility lets ClipShelf remove the shortcut and paste the saved replacement text.

## Build And Run

```bash
./script/build_and_run.sh
```

The built app bundle is created at:

```text
dist/ClipShelf.app
```

The run script also installs the verified app bundle to:

```text
/Applications/ClipShelf.app
```

## Privacy

ClipShelf does not use cloud sync, analytics, or external services. Clipboard history and snippets stay on this Mac.

Do not store passwords, private keys, API tokens, banking details, or other sensitive secrets as snippets.

## Open Source

If you want to contribute, start with `CONTRIBUTING.md`. For private vulnerability reports, use `SECURITY.md`. Contributor expectations live in `CODE_OF_CONDUCT.md`.
