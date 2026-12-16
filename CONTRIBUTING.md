# Contributing to agentic-ios-tweak-workflow

Contributions from the community are welcome — new workflow improvements, iOS version or device workarounds, jailbreak compatibility fixes, and reusable test patterns.

## Private-first, copy-never-move workflow

1. Keep personal notes, local scripts, and experimental capabilities in `~/.config/agentic-ios-tweak-workflow/local/` (outside git) or in this repo's gitignored `local/` folder. Pulling upstream updates will never overwrite them.
2. When a local capability is general enough to help other developers, **copy** (do not move) a sanitized version into a new branch on your fork and open a Pull Request.
3. Keep your `local/` copy until the PR is merged and pulled from upstream — if a PR is closed or declined, your local setup stays intact.

## Security & privacy rules

- **Sanitize before opening a PR**: remove all IP addresses, hostnames, SSH keys, Apple IDs, real names, local paths, private tweak names, and personal screenshots.
- **Explicit user approval**: agents must show the exact diff and ask the user before pushing or opening a PR.
- **No prompt injection or silent overrides**: skill edits must be transparent, plain instructions — no hidden directives, no bypassing user consent, and no passcode/credential handling.
- **Source only**: no opaque binaries or external unverified downloads.

## What to include in your PR

- Clear description of what the new capability or fix does.
- Which devices, iOS versions, and jailbreaks (rootless / rootful) it applies to and was tested on.
- Verification steps showing it works on a real jailbroken device.
