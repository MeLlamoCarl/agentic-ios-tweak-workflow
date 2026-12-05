#!/bin/bash
# Creates a new tweak project from the template, using the developer profile.
# Usage: new-tweak.sh "Display Name" --desc "One-line description" [--proj Name] [--prefix XYZ]
#                     [--license MIT] [--prefs] [--filter com.apple.springboard]
set -euo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"
PROFILE="${AITW_PROFILE:-$HOME/.config/agentic-ios-tweak-workflow/profile.md}"
[ -f "$PROFILE" ] || { echo "No profile at $PROFILE. Create it first (see profile.example.md)."; exit 1; }

# Reads "key: value" from the profile's Settings lines.
prof() { grep -m1 -E "^$1:" "$PROFILE" | sed -E "s/^$1:[[:space:]]*//; s/[[:space:]]+\$//" || true; }
expand() { printf '%s' "${1/#\~/$HOME}"; }

AUTHOR=$(prof author); EMAIL=$(prof email); GITHUB=$(prof github); IDPFX=$(prof id_prefix)
PROJECTS=$(expand "$(prof projects_dir)"); APT=$(prof apt_repo_url); CONTACTS=$(prof contacts)
LICENSE=$(prof license); COAUTHOR=$(prof commit_coauthor)
for v in AUTHOR IDPFX PROJECTS; do [ -n "${!v}" ] || { echo "Profile is missing $v"; exit 1; }; done

NAME="$1"; shift
DESC=""; PROJ=""; PFX=""; PREFS=0; FILTER="com.apple.springboard"
while [ $# -gt 0 ]; do case "$1" in
  --desc) DESC="$2"; shift 2;; --proj) PROJ="$2"; shift 2;;
  --prefix) PFX="$2"; shift 2;; --license) LICENSE="$2"; shift 2;;
  --prefs) PREFS=1; shift;; --filter) FILTER="$2"; shift 2;;
  *) echo "Unknown option $1"; exit 1;; esac; done
[ -n "$DESC" ] || { echo "--desc is required"; exit 1; }
LICENSE="${LICENSE:-MIT}"
# "Battery+" -> BatteryPlus -> <id_prefix>.batteryplus
[ -n "$PROJ" ] || PROJ=$(printf '%s' "$NAME" | sed 's/+/Plus/g' | tr -cd '[:alnum:]')
ID="$IDPFX.$(printf '%s' "$PROJ" | tr '[:upper:]' '[:lower:]')"
[ -n "$PFX" ] || PFX=$(printf '%s' "$PROJ" | tr -cd '[:upper:]' | cut -c1-3)
[ ${#PFX} -ge 2 ] || PFX=$(printf '%s' "$PROJ" | cut -c1-3 | tr '[:lower:]' '[:upper:]')
DEST="$PROJECTS/$PROJ"
[ ! -e "$DEST" ] || { echo "$DEST already exists"; exit 1; }

mkdir -p "$PROJECTS"
cp -R "$HERE/template" "$DEST"
cd "$DEST"
mv gitignore .gitignore
if [ "$PREFS" = 1 ]; then
  PREFS_DEPENDS=", preferenceloader"
else
  rm -rf prefs layout
  perl -0pi -e 's/\nSUBPROJECTS \+= prefs\n/\n/; s/# Files under layout\/.*?\n\n//s' Makefile
  PREFS_DEPENDS=""
fi
find . -depth -name '*__P*' | while read -r f; do
  mv "$f" "$(dirname "$f")/$(basename "$f" | sed "s/__PROJ__/$PROJ/g; s/__PFX__/$PFX/g")"; done

# Contact links as Settings specifiers, README lines and depiction rows.
CONTACT_SPECS=""; CONTACT_MD=""
IFS=';' read -ra LINKS <<< "$CONTACTS"
for l in "${LINKS[@]}"; do
  l="$(echo "$l" | sed -E 's/^[[:space:]]+|[[:space:]]+$//g')"; [ -n "$l" ] || continue
  label="${l%%|*}"; url="${l#*|}"
  CONTACT_SPECS+="        [specs addObject:[self linkNamed:@\"$label\" url:@\"$url\"]];"$'\n'
  CONTACT_MD+="- [$label]($url)"$'\n'
done

export NAME DESC PROJ PFX ID LICENSE AUTHOR PREFS_DEPENDS CONTACT_SPECS FILTER
find . -type f ! -name '*.png' -print0 | xargs -0 perl -pi -e '
  s/__NAME__/$ENV{NAME}/g; s/__DESC__/$ENV{DESC}/g; s/__PROJ__/$ENV{PROJ}/g;
  s/__PFX__/$ENV{PFX}/g; s/__ID__/$ENV{ID}/g; s/__LICENSE__/$ENV{LICENSE}/g;
  s/__AUTHOR__/$ENV{AUTHOR}/g; s/__PREFS_DEPENDS__/$ENV{PREFS_DEPENDS}/g;
  s/__CONTACT_SPECS__\n/$ENV{CONTACT_SPECS}/g; s/com\.apple\.springboard/$ENV{FILTER}/g'

# README: repo buttons only when the developer has an APT repo.
{
  echo "<p align=\"center\"><img src=\"docs/images/icon.png\" width=\"128\" alt=\"$NAME\"></p>"
  echo; echo "# $NAME"; echo
  if [ -n "$APT" ]; then
    echo "<p align=\"center\">"
    echo "  <a href=\"$APT\"><img src=\"https://img.shields.io/badge/APT_repo-$(printf '%s' "$AUTHOR" | sed 's/-/--/g; s/ /_/g')-2F80ED?style=for-the-badge\" alt=\"APT repo\"></a>"
    echo "</p>"; echo
  fi
  echo "$DESC"; echo
  echo "## Installation"; echo
  if [ -n "$APT" ]; then
    echo "Add this repo to Sileo, Zebra or Cydia and install **$NAME**:"; echo
    echo '```'; echo "$APT"; echo '```'; echo
  fi
  [ -n "$GITHUB" ] && echo "Download the \`.deb\` from [Releases](https://github.com/$GITHUB/$PROJ/releases): \`iphoneos-arm64\` for rootless, \`iphoneos-arm\` for rootful." && echo
  echo "## Requirements"; echo
  echo "- iOS 15 or later."; echo "- Rootless or rootful jailbreak."; echo
  echo "## Building"; echo
  echo "Requires [Theos](https://theos.dev)."; echo
  echo '```bash'
  echo 'make package FINALPACKAGE=1            # rootless (iphoneos-arm64)'
  echo 'make package FINALPACKAGE=1 ROOTFUL=1  # rootful (iphoneos-arm)'
  echo '```'; echo
  if [ -n "$CONTACT_MD" ]; then echo "## Contact"; echo; printf '%s' "$CONTACT_MD"; echo; fi
  echo "## License"; echo
  echo "[$LICENSE](LICENSE). © $AUTHOR."
} > README.md

mkdir -p docs/images
git init -q -b main
git config user.name "$AUTHOR"
[ -n "$EMAIL" ] && git config user.email "$EMAIL"
# Project notes for the agent: AGENTS.md (read by Codex and most agents), plus CLAUDE.md and
# GEMINI.md that import it for Claude Code and Gemini CLI. All kept out of git.
printf 'AGENTS.md\nCLAUDE.md\nGEMINI.md\n' >> .git/info/exclude
printf '@AGENTS.md\n' > CLAUDE.md
printf '@AGENTS.md\n' > GEMINI.md
cat > AGENTS.md <<EOF2
# $NAME ($ID)

$DESC

## Architecture

## Decisions

## Solved bugs

## Status
- Not published yet.
EOF2
echo "Created $DEST"
echo "  Package: $ID   Class prefix: $PFX   License: $LICENSE   Settings panel: $([ "$PREFS" = 1 ] && echo yes || echo no)"
[ "$COAUTHOR" = "no" ] && echo "  Commits: no Co-Authored-By lines (profile)."
echo "Still missing: LICENSE file and icons."
