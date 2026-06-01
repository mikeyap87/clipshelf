# ClipShelf Instructions

## Working Style

- Keep changes small, reversible, and tied to the local clipboard/snippet workflow.
- Explain whether a change improves clipboard capture, text expansion, privacy, or setup.
- Do not add cloud sync, analytics, or external providers without explicit approval.

## Safety

- Do not commit local clipboard data, snippet exports, or other user-generated private content.
- Keep future secrets in local environment files only.
- Respect the app's privacy posture: local-first, low-surprise, and transparent.

## Documentation

- Keep `README.md` focused on setup and everyday use.
- Keep `docs/PROJECT.md` current when product behavior, permissions, or storage decisions change.

## QA

- Run `swift build` before marking code edits complete.
- For text-expansion changes, verify trigger detection, replacement, clipboard restoration, and permission behavior when practical.
