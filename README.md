# agentic-ios-tweak-workflow

An agent skill (Claude Code and other agents that read `SKILL.md` skills) for building iOS jailbreak
tweaks end to end, **with the agent testing on the real device by itself**.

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

## Install

On your Mac:

```bash
git clone https://github.com/MeLlamoCarl/agentic-ios-tweak-workflow ~/.claude/skills/agentic-ios-tweak-workflow
git clone https://github.com/PoomSmart/ios-logos-tweak ~/.claude/skills/ios-logos-tweak
```

You also need [Theos](https://theos.dev), GitHub CLI (`gh`) for releases, and SSH access as root to a
jailbroken test device.

On the test device, add `https://mellamocarl.github.io/repo/` to Sileo, Zebra or Cydia and install
**AgenticiDeviceControl** (or grab the `.deb` from its releases).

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
