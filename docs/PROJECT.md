# ClipShelf Project

## Product

ClipShelf is a native Mac productivity utility that combines clipboard history with long-form text snippets and automatic shortcut expansion.

## Who It Serves

The first users are solo operators, founders, developers, support-heavy users, and anyone who repeatedly reuses personal or business text such as emails, application answers, bios, proposal sections, signatures, prompt templates, URLs, and long reusable replies.

## Problem

Apple Text Replacement is useful for short text, but it becomes unreliable for long multi-paragraph content. A normal clipboard only remembers the current item. ClipShelf gives users one local place to save copied history and turn useful copied text into shortcuts like `;proposal`.

## Core Features

- Clipboard history for text, links, images, and file references.
- Searchable history with delete, clear, pin, and copy-again actions.
- Persistent split-pane widths for Clipboard, Snippets, and Pinned Items.
- Manual drag reordering for clipboard items and snippets.
- Smart local item titles for text, links, files, and OCR-readable copied images/screenshots.
- Manual title editing for clipboard items.
- Snippet library with title, shortcut trigger, replacement body, tags, and enabled state.
- Save any copied text item as a snippet.
- Local snippet export/import backups.
- Automatic typed shortcut replacement for long snippets.
- Clipboard restoration after automatic expansion so the user's previous clipboard comes back.
- Menu bar controls for opening the app, pausing capture, and toggling text replacement.
- Privacy settings for paused capture, excluded apps, and likely-secret skipping.
- Help/onboarding section with setup checklist, workflow explanations, and shortcut guidance.

## Positioning

ClipShelf is a local-first Mac utility, not a cloud notes app or team snippet system. It should feel fast, plain, and trustworthy.

## Current Architecture

- Swift Package Manager macOS executable.
- SwiftUI app with a normal main window and menu bar extra.
- AppKit pasteboard access through `NSPasteboard`.
- Global keyboard event monitoring through a `CGEvent` tap.
- Local on-device image text recognition through Apple's Vision framework.
- Local JSON storage under `~/Library/Application Support/ClipShelf`.
- Copied images are stored as PNG files under `~/Library/Application Support/ClipShelf/Images`.

## Permission Constraints

macOS controls global typing and paste automation. ClipShelf can build and launch without those permissions, but automatic replacement needs the user to approve Accessibility/Input Monitoring. Without those permissions, clipboard history can still be useful, but the main shortcut expansion goal remains blocked.

The app now checks both permissions separately in Settings:

- Input Monitoring: required to see typed triggers such as `;batch`.
- Accessibility: required to delete the trigger and paste the saved snippet.

## Setup

Run:

```bash
./script/build_and_run.sh
```

Then grant permissions from inside ClipShelf Settings if automatic text replacement is needed.

The run script now installs and launches `/Applications/ClipShelf.app` by default so macOS permissions attach to the normal installed app path instead of the temporary `dist` copy.

## Important Decisions

- ClipShelf stays separate from Meeting Intelligence because it has a different always-on privacy model.
- V1 prioritizes automatic typed replacement over a picker because the primary workflow aims for zero extra search/select steps.
- QuickPicker-style search can be added later as a fallback for apps that block automatic expansion.
- Cloud sync, rich text, OCR, and iPhone sync are intentionally out of V1.
- Four logo directions are tracked in `docs/LOGO_OPTIONS.md`; the current in-app mark and generated app icon follow option 2.

## Current Limitations

- Trigger detection currently assumes a standard US-style keyboard mapping for common letters, numbers, and punctuation.
- Some apps may block simulated backspace/paste behavior even after permissions are granted.
- The app detects obvious secrets, but it cannot guarantee every private value is caught.
- Optional cloud AI naming is not enabled. Current title generation is local only, including on-device OCR for readable image text.

## Latest UX Pass

The 2026-05-05 UX pass removed crowded top toolbar controls, replaced nested navigation split views with cleaner Mac split panes, moved bulk actions into section headers, added contextual empty states, and added a Help section for onboarding.
