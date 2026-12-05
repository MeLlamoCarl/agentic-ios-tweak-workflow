# agentic-ios-tweak-workflow

An agent skill (Claude Code and other agents that read `SKILL.md` skills) for building iOS jailbreak
tweaks end to end, **with the agent testing on the real device by itself**.

> **Real devices only, not the iOS Simulator.** Jailbreak tweaks are injected into system processes
> such as SpringBoard, which only happens on a jailbroken iPhone, iPad or iPod touch. The agent builds
> on your Mac, installs the package on that device over SSH and checks the result on its screen.

```
idea → project from template → build (rootless + rootful) → install → aic respring
     → agent opens, taps, types and screenshots on the device → fix → publish (GitHub + APT repo)
```

It works together with:

| Piece | Role |
| --- | --- |
| **agentic-ios-tweak-workflow** (this repo) | The workflow: create, build, install, test, publish. |
| [ios-logos-tweak](https://github.com/PoomSmart/ios-logos-tweak) by PoomSmart | How to write the hooks (Logos best practices). |
| [AgenticiDeviceControl](https://github.com/MeLlamoCarl/AgenticiDeviceControl) | Tweak on the test device: the `aic` command to see and control the screen over SSH. |

## Requirements

**Mac**
- macOS with Xcode or the Xcode Command Line Tools (`xcode-select --install`).
- [Homebrew](https://brew.sh) and these packages: `brew install make dpkg xz zstd gh`
  (GNU make 4+ for Theos, `dpkg-scanpackages`/`xz`/`zstd` for an APT repo, `gh` for GitHub releases).
- [Theos](https://theos.dev/docs/installation-macos) with an iOS SDK (the template also uses the 16.5 SDK
  for Settings panels).
- `git`, and `gh auth login` done if you will publish to GitHub.
- An SSH key that logs in to the device as root without a password (`ssh-copy-id root@<device>`).
- An AI coding agent that loads skills, such as [Claude Code](https://claude.com/claude-code).

**Test device**
- A jailbroken iPhone, iPad or iPod touch on iOS 15 or later, rootless (e.g. Dopamine, palera1n) or
  rootful.
- A package manager (Sileo, Zebra or Cydia), OpenSSH, and a tweak injection library (ElleKit or
  Substrate), which jailbreaks usually install.
- **AgenticiDeviceControl** installed (see below).
- On the same network as the Mac, with a fixed or known IP address. Set Auto-Lock to Never while the
  agent works: it can wake the screen but never unlocks a passcode.

**Skills**
- This skill and [ios-logos-tweak](https://github.com/PoomSmart/ios-logos-tweak) by PoomSmart
  (clone both; `setup.sh` adds it if missing).

**Optional**
- A GitHub account for source code and releases.
- An APT repo of your own (for example on GitHub Pages) if you want users to install from Sileo.

## Install

1. On your Mac, clone both skills **before** opening your agent (a skill added while a session is
   running is only loaded by the next session), then run the setup check:
   ```bash
   git clone https://github.com/MeLlamoCarl/agentic-ios-tweak-workflow ~/.claude/skills/agentic-ios-tweak-workflow
   git clone https://github.com/PoomSmart/ios-logos-tweak ~/.claude/skills/ios-logos-tweak
   ~/.claude/skills/agentic-ios-tweak-workflow/scripts/setup.sh
   ```
   `setup.sh` lists anything missing on the Mac (and clones ios-logos-tweak if you skipped it).
2. On the test device, add `https://mellamocarl.github.io/repo/` to Sileo, Zebra or Cydia and install
   **AgenticiDeviceControl** (or install the `.deb` from its
   [releases](https://github.com/MeLlamoCarl/AgenticiDeviceControl/releases)).
3. Check the whole setup, device included:
   ```bash
   ~/.claude/skills/agentic-ios-tweak-workflow/scripts/setup.sh --device root@<device>
   ```
4. Ask your agent to start a tweak. The first time, it asks a few questions to create your profile.

## Your profile

Nothing personal is hard-coded. The first time you use the skill, the agent asks for your author
name, package id prefix, GitHub user, license, languages, APT repo, contact links and test device,
and saves them to `~/.config/agentic-ios-tweak-workflow/profile.md` (see
[profile.example.md](profile.example.md)). As you work, it adds what it learns about your machine and
device under **Learned**, so later sessions start where the last one stopped. Updating the skill never
touches your profile.

## What's inside

- `SKILL.md`: the workflow the agent follows.
- `reference/aic.md`: testing on the device with `aic`, and lessons learned.
- `scripts/setup.sh`: installs ios-logos-tweak and checks the Mac, the profile and the device.
- `scripts/new-tweak.sh`: creates a tweak project from `template/` using your profile
  (`--prefs` adds a Settings panel).
- `template/`: Theos project (rootless by default, rootful with `ROOTFUL=1`).
- `depiction-template/`: Sileo (`sileo.json`) and web depictions.
- `apt-repo-template/update.sh`: rebuilds `Packages`/`Release` for a static APT repo (GitHub Pages).

## Safety

The agent never types the device passcode, asks before every push, release or repo change, and keeps
personal data out of published screenshots. Anyone with root SSH access to the test device can control
its screen while AgenticiDeviceControl is installed: change the default root password.

## License

[MIT](LICENSE). © MeLlamoCarl.
