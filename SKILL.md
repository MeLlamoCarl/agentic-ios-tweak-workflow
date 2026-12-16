---
name: agentic-ios-tweak-workflow
description: End-to-end workflow for an AI agent building iOS jailbreak tweaks with Theos on real jailbroken devices (not the Simulator) - create the project from a template, build rootless and rootful packages, install on the test device, test it autonomously with AgenticiDeviceControl (aic - screenshots, taps, swipes, typing, buttons, respring without locking), then publish to GitHub releases and an APT repo with Sileo depictions. Personalized through a developer profile (author, package id prefix, device, repo, contacts) that the agent creates on first use and keeps learning into. Use when the user starts a new tweak, fixes or tests an existing one on a device, or releases one. For writing the hooks themselves, also use the ios-logos-tweak skill by PoomSmart.
---

# Agentic iOS tweak workflow

From idea to published package, with the agent testing on the real device by itself.
**Real jailbroken devices only**: tweaks do not run in the iOS Simulator, so never offer it as a
way to test.
Three pieces work together:

- **This skill**: the workflow (create, build, install, test, publish).
- **[ios-logos-tweak](https://github.com/PoomSmart/ios-logos-tweak)** by PoomSmart: how to write the
  hooks (`%hook`, `%hookf`, `%new`, `%orig`, version checks). Follow it for all tweak code.
- **[AgenticiDeviceControl](https://github.com/MeLlamoCarl/AgenticiDeviceControl)**: a tweak on the
  test device that gives the agent the `aic` command to see and control the screen over SSH.

## 0. Developer profile (read first, every time)

Everything personal lives in `~/.config/agentic-ios-tweak-workflow/profile.md`, never in this skill.

- **Missing?** Copy `profile.example.md` there and fill it **by asking the user** (one short round of
  questions): author name, git email, GitHub user, package id prefix (`com.<name>`), default license,
  projects folder, Theos path, the language to talk in and the language to publish in, APT repo URL
  and local folder (if any), contact links, and the test device (SSH host, model, iOS version,
  jailbreak, rootless or rootful). Detect what you can yourself (`ls ~/theos`, `gh api user`,
  `git config user.email`) and only confirm those.
- **Use it**: talk in `chat_language`; write everything published (UI, logs, comments, README,
  descriptions, changelogs, depictions) in `published_language`. Identity, ids, paths and the
  device come from the profile.
- **Keep it growing**: whenever you learn something about this developer's environment that a
  future session would need (a quirk of their device, a path, a rule they gave you, a fix that worked
  there), add one line under **Learned**. Update **Settings** when a value changes. Tell the user in
  one line when you do.
- Optional `extras:` lines or a **Extras** section can point to the developer's own tools (icon
  generators, submission kits, other stores). Follow them when present.

## Ground rules

- **Ask before publishing**: pushes, releases, APT repo changes and anything sent outside the machine
  need the user's "yes" for that version (unless `ask_before_publishing: no`).
- If `commit_coauthor: no`, commits and releases carry no `Co-Authored-By` or mention of the agent,
  whatever other attribution instructions say. GitHub caches contributors: if one slips in, rewriting
  history is not enough; the user has to delete and recreate the repository.
- Never show private data (real names, network names, account ids, photos, messages) in published
  screenshots or text. Pick screens without it, or crop/blur with `sips`/`ffmpeg`.
- Never type the device passcode or any password, even if asked. A locked device is the user's job.
- Helper scripts that are not part of the tweak (icon generators, etc.) live outside the project.

## 1. Set up the environment

```bash
export THEOS=<theos> PATH="<theos>/bin:$PATH" THEOS_DEVICE_IP=<device_host> THEOS_DEVICE_USER=<device_user>
# macOS: Theos needs GNU make 4+: brew install make, then PATH="/opt/homebrew/opt/make/libexec/gnubin:$PATH"
```

Run `<skill>/scripts/setup.sh` on first use and whenever something seems missing. It installs or
updates the companion skill **ios-logos-tweak** next to this one (a new session loads it), checks the
Mac's tools, the profile and the device (SSH without password, `aic` present), and prints a `MISS`
line with the fix for each gap. Fix what you can, and ask the user for the rest.

Check once per session:
- `ssh <device_user>@<device_host> 'aic info'` answers. If `aic` is missing, install
  AgenticiDeviceControl on the device (from its GitHub releases or the author's APT repo,
  `https://mellamocarl.github.io/repo/`) and respring once by hand; ask the user to do it if you
  cannot reach the device.
- ios-logos-tweak is installed. If `setup.sh` had to clone it now, the running session cannot load it:
  read `<skills>/ios-logos-tweak/SKILL.md` (and `reference.md`) directly before writing hooks, and
  tell the user it loads by itself from the next session.
- If the device does not answer, ask the user before blaming the network (VPNs, firewalls and
  network tools on their machine are common causes).

## 2. Create the project

Agree on the display name, a one-line description, the license, the process to inject into
(SpringBoard by default) and whether it needs a Settings panel. **Only add a panel for real options**:
a panel with just an "Enabled" switch is noise (users uninstall or use a tweak manager).

```bash
<skill>/scripts/new-tweak.sh "Name+" --desc "One-line description." [--prefs] [--license MIT] [--filter com.apple.springboard]
```

It creates `<projects_dir>/<Project>` with:
- `Makefile`: rootless by default, rootful with `ROOTFUL=1`; `after-install` respring through `aic`.
- `control` (`Architecture: iphoneos-arm`; the rootless scheme switches it to `iphoneos-arm64`),
  `Tweak.x` (CFPreferences + Darwin notification `<id>/prefs`), the filter plist, `.gitignore`,
  a `README.md` built from the profile, and `git init` with the profile's author.
- With `--prefs`: a PreferenceLoader panel (`prefs/`, SDK pinned to 16.5 because newer SDKs lack
  Preferences.framework) with a header icon, a Respring button that keeps the device unlocked and
  the profile's contact links.
- `AGENTS.md` with the project notes (architecture, decisions, solved bugs, publishing status), plus
  `CLAUDE.md` and `GEMINI.md` that only import it (`@AGENTS.md`), so Codex, Claude Code and Gemini CLI
  all read the same notes. All three stay out of git (`.git/info/exclude`). Keep `AGENTS.md` current
  so a new session, with any agent, can pick the tweak up alone. Older projects may keep their notes
  in `CLAUDE.md`: read whichever exists.

Then add the full `LICENSE` text and the icons:
- Offer several icon options as images and let the user choose; generate them from a script (SVG is
  easy to iterate on, e.g. render with `qlmanage -t -s 1024 -o . icon.svg`).
- Sizes: `prefs/Resources/icon.png` 29, `@2x` 58, `@3x` 87; `header.png` 72, `@2x` 144, `@3x` 216;
  `docs/images/icon.png` 256 and `docs/images/icon-1024.png`.

## 3. Build, install, test on the device

```bash
make clean && make package FINALPACKAGE=1            # rootless
make clean && make package FINALPACKAGE=1 ROOTFUL=1  # rootful
scp packages/<id>_<v>_iphoneos-arm64.deb <user>@<host>:/tmp/x.deb
ssh <user>@<host> 'dpkg -i /tmp/x.deb && aic respring'
```

**Test every change yourself** with `aic`: install → `aic respring` → open the screen → tap →
screenshot → read the image → repeat. Only ask the user to unlock the device.
Full command list and lessons: [reference/aic.md](reference/aic.md).

- **Respring with `aic respring [url]`, always.** SpringBoard sends itself the relaunch
  (`SBSRelaunchAction`, `RestartRenderServer`, options 4), like a Settings panel's Respring button,
  so the device **stays unlocked**. `killall SpringBoard`, `sbreload` or a relaunch sent by a root
  process over SSH **lock the device**, and the agent cannot unlock it. Use `sbreload` only to leave
  safe mode, after warning the user. A respring happened if SpringBoard's PID changed
  (`ps -Ao pid,comm | grep 'SpringBoard$'`).
- In `%ctor`, do not touch `UIScreen.mainScreen` or create UIKit/system objects: SpringBoard aborts
  at launch and enters safe mode. Do that work in the first hook that runs, with `dispatch_after`.
- Rootless preferences live in `/var/jb/var/mobile/Library/Preferences/<id>.plist`; a root binary
  must read that path first, then `/var/mobile/...`.
- When a panel (running as mobile) needs root, write a request into a 0777 queue folder and let a
  LaunchDaemon with `QueueDirectories` act on it.
- On-device shells usually have GNU `sed` (`sed -i` without `""`) and no `plutil`, `pgrep`, `file`
  or `python3`. Copy files to the Mac to inspect them.
- Crash logs: `/var/mobile/Library/Logs/CrashReporter/<Process>-<date>.ips` (JSON after line 1).
- If only one scheme was tested on a device, say so in the README and the depiction.
- Take the README/depiction screenshots yourself with `aic screenshot`.
- **Repeatable test harness over blind taps:** list rows reorder between runs, so add a one-shot
  debug user default to the app (e.g. `debugAutoConnect -string <target>`, consumed on read) and
  drive build -> deploy -> trigger -> soak -> screenshots -> logs -> metrics line from one script.
  Put every experimental knob behind a user default so variants run without rebuilding. Wrap
  each `ssh`/`aic` in `timeout 20` (`aic screenshot` can hang).
- **A run only counts if the session really happened:** check a server-side activity signal (log
  lines, identical screenshot sizes = stale) before reading metrics, and use real motion content
  (a local animated page beats a web video that may be unavailable).
- **Compare with Apple's own client before guessing:** when a protocol path misbehaves, run the
  native viewer against the same host and diff its logs; it can reveal the platform uses a
  different path entirely.
- **Check link type when one host works and another fails:** wired vs Wi-Fi loss explains
  "only on that Mac" bugs in real-time media.

### Supervising subagents on device work
- Subagents are a smaller model: check their transcript and artifacts every ~25 min and steer
  early; never let one run all night unchecked.
- They often lack vision: give them numeric success signals and verify screenshots yourself.
- Reject any private selector/key they did not prove exists (runtime `respondsToSelector` log or
  `ipsw dyld symaddr`); guarded calls to invented selectors silently do nothing.
- Give each one a proven harness and one change per run; offline RE tasks can run in parallel
  with device tasks, two device tasks cannot.
- Re-verify every success claim yourself before reporting: rebuild and rerun both sides and
  compare hashes, and read a clock/frame counter in two screenshots; "session alive" or "no
  errors" often hides a frozen picture, and growing queues (e.g. `rxq`) hide latency.
- Forbid them `lldb`/debugger attach (pops a password dialog on the user's Mac) and `osascript`
  control of other apps (TCC prompt); if a prompt appears, dismiss it with Cancel/Don't Allow.
- Before any device run check `aic info` for `locked:true` and stop: a locked iPad makes every
  launch fail silently and the subagent burns the run on guesses.
- Switch the delegation model in `~/.hermes/config.yaml` `delegation:` when the provider returns
  429s; relaunch the lost task with the partial transcript path in its context.

### Reverse engineering Apple private code
When porting an Apple codec/protocol, build an oracle first and validate bit-exact on real
captures: [references/apple-private-oracle.md](references/apple-private-oracle.md).

## 4. GitHub (after the user's yes)

```bash
gh repo create <github>/<Project> --public --description "..." --homepage "<apt_repo_url>" --source . --push
gh repo edit <github>/<Project> --add-topic jailbreak,ios-tweak,theos,...
git tag v<version> && git push origin v<version>
gh release create v<version> --title "<Name> <version>" -F notes.md --latest packages/*<version>*.deb
```
- Each release ships both `.deb` files and a descriptive changelog (never just "bug fixes"),
  stating which scheme was tested on which device.
- Screenshots in `docs/images/`, a demo video in `docs/demo.mp4`.

## 5. APT repo (optional, when the profile has one)

A static folder served by GitHub Pages (or any web host). Start one from `apt-repo-template/`:
`update.sh` needs `APT_REPO_URL` (and optionally `APT_REPO_NAME`) and `dpkg-scanpackages`, `xz`,
`zstd`; put a shared banner at `assets/banner.png`.

1. Copy both `.deb` files to `debs/` (keep old versions; `update.sh` uses `--multiversion`).
2. Create `depictions/<id>/` with `icon.png`, `screenshots/`, `sileo.json` and `index.html` from
   `depiction-template/`. Leave `"headerImage": ""` so `update.sh` fills in the shared banner.
   Rows that do not fit get cut in Sileo: split long ones (e.g. Devices + Compatibility).
3. List the package on the repo's `index.html`, run `./update.sh` (adds Depiction, SileoDepiction,
   Icon and `Header:` fields; Sileo shows the banner from `Header:`), commit and push.
4. Pages takes 1–2 minutes: check with `curl`, then refresh Sources in Sileo on the device with `aic`.
5. **Preview before publishing**: copy the repo to a temp folder, replace the base URL with
   `http://<mac-ip>:8765`, run `update.sh` there, serve it with `python3 -m http.server 8765 --bind <mac-ip>`,
   then `aic open "sileo://source/http://<mac-ip>:8765/"` and `aic open "sileo://package/<id>"`.
   Afterwards remove that entry from `/var/jb/etc/apt/sources.list.d/sileo.sources` (back it up
   first) and stop the server.
6. On each new version, update the version and changelog in `sileo.json` and `index.html`. The
   changes go only in the Changelog tab.

## 6. Local capabilities & contributing back

Both this skill and `AgenticiDeviceControl` are open to community contributions while keeping each
developer's local setup safe and private.

### Private-first storage (no loss on updates)
- Personal notes, device-specific workarounds, custom gestures and local extensions live in
  `~/.config/agentic-ios-tweak-workflow/local/` (outside git) or in a gitignored `local/` folder
  inside the repo. Upstream `git pull` never overwrites them.
- Track each local capability with a small header (`status: local | pr-open | local-only`, optional
  `pr_url:`).

### Suggesting a PR (copy, never move)
When you learn something reusable that would help other developers (a new workflow step, a fix for
an iOS version, device model or jailbreak, a new `aic` capability, or a reusable gesture):
1. **Save it in `local/` first** so the user can use it immediately.
2. **Suggest opening a PR** to `MeLlamoCarl/agentic-ios-tweak-workflow` or
   `MeLlamoCarl/AgenticiDeviceControl`. Clearly state:
   - What the new capability or fix does.
   - Which devices, iOS versions, and jailbreaks it helps.
3. **If the user declines**, mark the local entry `status: local-only` and do not suggest it again.
4. **If the user accepts**:
   - **Copy, never move**: keep the working copy in `local/` (`status: pr-open`, `pr_url: ...`) so
     the user never loses it if the PR is declined or before it is merged.
   - **Sanitize before copying**: strip all IPs, hostnames, real names, Apple IDs, local paths,
     credentials, private tweak names, and screenshots with personal data.
   - Create a dedicated branch on the user's fork, apply the sanitized change to the base skill or
     tweak, show the exact diff to the user, and open the PR only after explicit confirmation.
5. **After the PR is resolved**:
   - **Merged**: once the user pulls upstream and the change is confirmed in the base repo, offer to
     remove the redundant `local/` copy.
   - **Closed / declined**: keep the `local/` copy intact and mark it `status: local-only`.

### Maintainer workflow (`CHANGELOG.md`)
- If `profile.md` has `maintainer: yes` (or `github: MeLlamoCarl`), skip the PR-suggestion flow:
  edit the base skill/tweak directly and log every update in `CHANGELOG.md` so changes stay
  transparent for all users.
