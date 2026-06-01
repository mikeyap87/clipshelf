# Contributing to ClipShelf

Thanks for helping improve ClipShelf.

## What To Optimize For

- Keep the app local-first and privacy-conscious.
- Prefer small, reversible changes over broad rewrites.
- Make permission and trust-boundary changes explicit in pull requests.
- Update `README.md` or `docs/PROJECT.md` when setup, permissions, or workflow meaning changes.

## Local Setup

```bash
./script/build_and_run.sh
```

## Checks

```bash
swift build
```

Run checks before opening a pull request.

## Safety Expectations

- Do not commit exported snippet backups, private clipboard samples, or local application-support data.
- Do not add cloud sync or analytics behavior without documenting the trust boundary first.
- Keep the app understandable for non-technical users who rely on predictable local behavior.

## Pull Request Notes

Please include:

- what changed
- why it matters
- what you verified
- any remaining permission or platform-specific caveats
