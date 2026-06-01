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

## Finding Work

- Read [ROADMAP.md](ROADMAP.md) for current maintainer priorities.
- Look for issues whose titles start with `starter:` if you want a smaller first contribution.
- Look for issues whose titles start with `help wanted:` if you want a broader task that still has a clear maintainer direction.
- If you want to propose a larger behavior change, open an issue before building it.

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
