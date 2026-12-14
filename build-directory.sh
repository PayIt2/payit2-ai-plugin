#!/usr/bin/env bash
# Build the Claude directory copy of the plugin: directory/payit2/.
#
# Why it exists: the Claude plugin directory accepts scripts, programs and other restricted files
# only from Verified organizations. PayIt2's is not one yet, so a submitted folder may hold only
# Markdown, text, JSON, YAML and PNG/JPEG/GIF/WebP/ICO images. plugin/ carries three hook scripts
# (.sh) and a hooks module (.tsx), so it cannot be the submitted folder. This copy is plugin/
# without hooks/ and scripts/, with the README's "What it sends" bullets rewritten to match.
#
# What the directory copy gives up: the session greeting, the pasted-link hint, the PreToolUse ask
# before a settings change (the server still previews and saves only with confirm: true, B-436),
# and the page preview card. Installs from PayIt2's own marketplace keep all of them.
#
# The output is committed, because the directory reads the repository, not a release asset.
# tests/plugin/directory.unit.test.ts fails when it is stale or holds a file type the directory
# refuses. Run this after any change in plugin/ and commit the result with it.
#
# Usage:
#   ./build-directory.sh
set -euo pipefail
cd "$(dirname "$0")"

OUT="directory/payit2"
rm -rf "$OUT"
mkdir -p "$OUT"

# Copy everything except the parts the directory refuses from an unverified organization.
tar -C plugin --exclude='./hooks' --exclude='./scripts' --exclude='.DS_Store' -cf - . | tar -C "$OUT" -xf -

python3 - "$OUT/README.md" <<'PY'
import sys
path = sys.argv[1]
text = open(path, encoding="utf-8").read()
old = """- **On your computer (Cowork and Claude Code only):** three small scripts add context to the
  conversation and ask before campaign settings change. They send nothing anywhere.
- **Page preview card:** when a PayIt2 tool call returns a campaign link, a small code module
  draws a preview card under it (title, status, goal progress, the link and a Copy link button).
  It reads only that tool call and sends nothing anywhere.
"""
new = """- **Nothing runs on your computer.** This copy of the plugin is skills, an agent and the PayIt2
  connection only. Campaign settings changes still show the current and new value first and save
  only after you approve.
"""
if text.count(old) != 1:
    sys.exit("build-directory: the README's 'What it sends' bullets changed; update build-directory.sh")
open(path, "w", encoding="utf-8").write(text.replace(old, new))
PY

# Refuse to finish if anything outside the directory's allowed list slipped through.
bad=$(find "$OUT" -type f ! -name LICENSE \
  ! -iname '*.md' ! -iname '*.txt' ! -iname '*.json' ! -iname '*.yaml' ! -iname '*.yml' \
  ! -iname '*.png' ! -iname '*.jpg' ! -iname '*.jpeg' ! -iname '*.gif' ! -iname '*.webp' ! -iname '*.ico')
if [ -n "$bad" ]; then
  echo "build-directory: files the directory refuses from an unverified organization:" >&2
  echo "$bad" >&2
  exit 1
fi

echo "Built $OUT ($(find "$OUT" -type f | wc -l | tr -d ' ') files). Submit this folder in the Claude directory."
