#!/usr/bin/env bash
# ops — install script
# Installs the ops skill and verifies its dependency chain (openspec + opsx commands).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Scope: default global (~/.claude/skills/ops); --project installs into ./.claude/skills/ops
TARGET="$HOME/.claude/skills/ops"
SCOPE="global (~/.claude/skills/ops)"
if [[ "${1:-}" == "--project" ]]; then
  TARGET="$(pwd)/.claude/skills/ops"
  SCOPE="project ($TARGET)"
fi

echo "ops installer"
echo "  scope: $SCOPE"
echo

# 1. Core dependency: openspec CLI.  Auto-install if missing.
if command -v openspec >/dev/null 2>&1; then
  echo "  ✔ openspec found: $(openspec --version 2>/dev/null || echo '?')"
else
  echo "  ⚠ openspec CLI not found — ops cannot work without it."
  echo
  if command -v npm >/dev/null 2>&1; then
    echo "  → Automatically installing via npm…"
    npm install -g openspec
    echo "  ✔ openspec installed: $(openspec --version 2>/dev/null)"
  else
    echo "  npm not found.  Please install Node.js / npm first, then run:"
    echo "    npm install -g openspec"
    echo "  (Skill will still be copied.  /ops won't work until openspec is available.)"
  fi
fi
echo

# 2. Install the skill (idempotent).
mkdir -p "$TARGET"
cp "$SCRIPT_DIR/SKILL.md" "$TARGET/SKILL.md"
echo "  ✔ installed SKILL.md → $TARGET"
echo

# 3. Remind about the per-project opsx commands ops dispatches to.
echo "Next: in each project where you'll use /ops, generate the opsx commands once:"
echo
echo "    openspec init --tools claude"
echo
echo "That creates .claude/commands/opsx/ (propose · apply · archive · explore),"
echo "which ops reads project state and dispatches to."
echo
echo "Done.  Try:  /ops <describe what you want to do>"
