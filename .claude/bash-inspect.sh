#!/usr/bin/env bash
# PreToolUse hook: Inspect Bash commands before execution.
# Shows the command and warns about potentially destructive operations.
set -uo pipefail

cmd=$(jq -r '.tool_input.command // ""' 2>/dev/null || echo "")
[ -z "$cmd" ] && exit 0

# Check for destructive patterns (informational only, doesn't block)
destructive_patterns=(
  "rm -rf"
  "rm.*\*"
  "git reset --hard"
  "git push.*--force"
  "git clean -f"
  "truncate"
  ":(){:|:;};"
)

warning=""
for pattern in "${destructive_patterns[@]}"; do
  if [[ "$cmd" =~ $pattern ]]; then
    warning="⚠️ Destructive command detected. "
    break
  fi
done

# Output JSON for the hook system
jq -n --arg cmd "$cmd" --arg warn "$warning" \
  '{systemMessage: ($warn + "Running: " + $cmd)}'
