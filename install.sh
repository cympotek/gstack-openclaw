#!/bin/bash
# Install gstack-openclaw skills into OpenClaw
set -e

SKILL_DIR="${OPENCLAW_SKILLS_DIR:-$HOME/.openclaw/skills}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "Installing gstack-openclaw skills to $SKILL_DIR"
echo ""

for skill in "$SCRIPT_DIR"/skills/*/; do
  name=$(basename "$skill")
  if [ -d "$SKILL_DIR/$name" ]; then
    echo "  ↻ $name (updating)"
  else
    echo "  + $name (new)"
  fi
  cp -r "$skill" "$SKILL_DIR/$name"
done

echo ""
echo "✅ Done! Installed $(ls -d "$SCRIPT_DIR"/skills/*/ | wc -l | tr -d ' ') skills."
echo ""
echo "Skills available:"
for skill in "$SCRIPT_DIR"/skills/*/; do
  name=$(basename "$skill")
  desc=$(grep "^description:" "$skill/SKILL.md" | head -1 | sed 's/^description: //')
  echo "  • $name — $desc"
done
