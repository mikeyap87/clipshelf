# ClipShelf

ClipShelf is a local-first macOS clipboard history and text expansion app for reusable text that is too large, too structured, or too awkward for Apple Text Replacement.

It is designed for people who regularly reuse long snippets such as proposals, outreach, support replies, templates, and notes, and who want those snippets to stay local instead of moving into a cloud clipboard manager.

- Save clipboard history while the app runs.
- Turn copied text into pinned snippets.
- Expand shortcuts like `;proposal` into long saved text.
- Keep data on-device with no cloud sync, analytics, or external service requirement.

## Project Status

This repository is an early open-source macOS 14+ MVP. It is already useful for local clipboard history and text expansion, but it is intentionally narrow: one Mac, local data, and explicit macOS permission requirements.

## Why This Project Exists

Apple Text Replacement works well for short phrases, but it gets awkward fast for long structured text, reusable templates, and snippet libraries that need search, pinning, reordering, and backup. ClipShelf is meant to fill that gap without turning clipboard history into a cloud product.

## Quick Start

Requirements:

- macOS 14 or newer
- Swift 6 toolchain through Xcode

Build and run:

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

## Current Capabilities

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

## Privacy And Permissions

Automatic text replacement requires macOS privacy permissions. Open ClipShelf, go to Settings, and use **Request Mac Permissions**. You may need to allow ClipShelf under:

- System Settings -> Privacy & Security -> Accessibility
- System Settings -> Privacy & Security -> Input Monitoring

Clipboard history works with fewer permissions, but automatic typed replacement will not work globally until macOS allows the app to watch typing and paste replacement text.

The Settings screen shows both permission states separately. Input Monitoring lets ClipShelf see typed shortcuts such as `;batch`; Accessibility lets ClipShelf remove the shortcut and paste the saved replacement text.

## Privacy

ClipShelf does not use cloud sync, analytics, or external services. Clipboard history and snippets stay on this Mac.

Do not store passwords, private keys, API tokens, banking details, or other sensitive secrets as snippets.

## Roadmap

See [ROADMAP.md](ROADMAP.md) for the current public maintainer priorities.

## Open Source

If you want to contribute, start with `CONTRIBUTING.md`. For private vulnerability reports, use `SECURITY.md`. Contributor expectations live in `CODE_OF_CONDUCT.md`.
