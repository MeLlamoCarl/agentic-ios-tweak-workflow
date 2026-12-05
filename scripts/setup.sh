#!/bin/bash
# First-run setup: installs the companion skill ios-logos-tweak (PoomSmart) next to this one and
# reports what is missing on the Mac. Safe to run again: it only updates what is already there.
# Usage: setup.sh [--device root@<host>]
set -uo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS_DIR="$(dirname "$(cd "$HERE" && pwd -P)")"
# When this skill is a symlink into ~/.claude/skills, install next to the link, not the target.
[ -d "$HOME/.claude/skills" ] && [ -e "$HOME/.claude/skills/$(basename "$HERE")" ] && SKILLS_DIR="$HOME/.claude/skills"
LOGOS="$SKILLS_DIR/ios-logos-tweak"
DEVICE=""
[ "${1:-}" = "--device" ] && DEVICE="${2:-}"

ok() { printf '  ok    %s\n' "$1"; }
miss() { printf '  MISS  %s\n' "$1"; MISSING=1; }
MISSING=0

echo "Companion skill"
if [ -d "$LOGOS/.git" ]; then
  git -C "$LOGOS" pull -q --ff-only 2>/dev/null && ok "ios-logos-tweak updated ($LOGOS)" || ok "ios-logos-tweak present ($LOGOS)"
elif [ -e "$LOGOS" ]; then
  ok "ios-logos-tweak present ($LOGOS)"
else
  if git clone -q https://github.com/PoomSmart/ios-logos-tweak "$LOGOS"; then ok "ios-logos-tweak installed ($LOGOS)"
  else miss "could not clone https://github.com/PoomSmart/ios-logos-tweak"; fi
fi

echo "Mac"
[ "$(uname)" = "Darwin" ] && ok "macOS" || miss "macOS (this workflow is tested on macOS)"
xcode-select -p >/dev/null 2>&1 && ok "Xcode command line tools" || miss "Xcode command line tools: xcode-select --install"
command -v brew >/dev/null && ok "Homebrew" || miss "Homebrew: https://brew.sh"
THEOS_DIR="${THEOS:-$HOME/theos}"
[ -d "$THEOS_DIR/makefiles" ] && ok "Theos ($THEOS_DIR)" || miss "Theos: https://theos.dev/docs/installation-macos"
ls "$THEOS_DIR/sdks" 2>/dev/null | grep -q '^iPhoneOS16.5' && ok "iPhoneOS16.5 SDK (Settings panels)" || miss "iPhoneOS16.5.sdk in $THEOS_DIR/sdks (only needed for Settings panels)"
GMAKE="$(brew --prefix 2>/dev/null)/opt/make/libexec/gnubin/make"
{ [ -x "$GMAKE" ] || make --version 2>/dev/null | grep -qE 'GNU Make [4-9]'; } && ok "GNU make 4+" || miss "GNU make 4+: brew install make"
for t in git ssh gh dpkg-scanpackages xz zstd; do
  command -v $t >/dev/null && ok "$t" || miss "$t: brew install $( [ $t = dpkg-scanpackages ] && echo dpkg || echo $t )"
done
gh auth status >/dev/null 2>&1 && ok "gh signed in" || echo "  note  gh not signed in (only needed to publish): gh auth login"

echo "Profile"
PROFILE="$HOME/.config/agentic-ios-tweak-workflow/profile.md"
[ -f "$PROFILE" ] && ok "$PROFILE" || echo "  todo  no profile yet: the agent creates it on first use"

if [ -z "$DEVICE" ] && [ -f "$PROFILE" ]; then
  h=$(grep -m1 '^device_host:' "$PROFILE" | sed 's/^device_host:[[:space:]]*//'); u=$(grep -m1 '^device_user:' "$PROFILE" | sed 's/^device_user:[[:space:]]*//')
  [ -n "$h" ] && DEVICE="${u:-root}@$h"
fi
if [ -n "$DEVICE" ]; then
  echo "Device ($DEVICE)"
  if ssh -o BatchMode=yes -o ConnectTimeout=5 "$DEVICE" true 2>/dev/null; then
    ok "SSH without password"
    ssh -o BatchMode=yes "$DEVICE" 'command -v aic >/dev/null' && ok "AgenticiDeviceControl (aic)" \
      || miss "AgenticiDeviceControl: add https://mellamocarl.github.io/repo/ in Sileo and install it"
  else
    miss "SSH as root without password: ssh-copy-id $DEVICE"
  fi
fi

[ "$MISSING" = 0 ] && echo "All set." || echo "Fix the MISS lines above, then run this again."
exit 0
