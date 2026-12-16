# Tweak developer profile

Copied to `~/.config/agentic-ios-tweak-workflow/profile.md` on first use and filled in by the agent
from the developer's answers. Scripts read the `key: value` lines under **Settings**; leave a value
empty when it does not apply. Everything under **Learned** is free text the agent keeps adding to.

## Settings

author: YourName
email: you@example.com
github: yourname
id_prefix: com.yourname
license: MIT
projects_dir: ~/iOS-Tweaks
theos: ~/theos
chat_language: English
published_language: English

# APT repo (optional). Leave empty if you only publish GitHub releases.
apt_repo_url:
apt_repo_dir:

# Contact links shown in Settings panels, READMEs and depictions: "Label|URL", separated by ";".
contacts: GitHub (yourname)|https://github.com/yourname

# Test device (reached over SSH as root, with AgenticiDeviceControl installed).
device_host: 192.168.1.50
device_user: root
device_desc: iPhone 13, iOS 17.0, Dopamine (rootless)
scheme: rootless

# Git and publishing rules.
commit_coauthor: no
ask_before_publishing: yes
# Set to yes only if you are the upstream maintainer (edits base repo + CHANGELOG.md directly).
maintainer: no

## Learned

- (The agent adds facts about this developer's machine, device and preferences here.)
