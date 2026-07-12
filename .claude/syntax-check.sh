#!/usr/bin/env bash
# PostToolUse hook: Check JavaScript/TypeScript syntax after edits.
# Receives hook input on stdin: { tool_name, tool_input: { file_path, content } }
set -uo pipefail

file_path=$(jq -r '.tool_input.file_path // .tool_response.filePath // ""' 2>/dev/null || echo "")
[ -z "$file_path" ] && exit 0

# Only check JS/TS files
case "$file_path" in
  *.js|*.mjs|*.cjs) ext="js" ;;
  *.ts|*.mts|*.cts) ext="ts" ;;
  *.jsx|*.tsx) ext="ts" ;;
  *) exit 0 ;;
esac

[ ! -f "$file_path" ] && exit 0

msg=""
pass=true

if [ "$ext" = "js" ]; then
  if ! node --check "$file_path" 2>/dev/null; then
    msg="$(node --check "$file_path" 2>&1 | head -5)"
    pass=false
  fi
elif [ "$ext" = "ts" ]; then
  if command -v tsc >/dev/null 2>&1; then
    out=$(tsc --noEmit "$file_path" 2>&1)
    if echo "$out" | grep -q "error TS"; then
      msg="$(echo "$out" | head -5)"
      pass=false
    fi
  fi
fi

if $pass; then
  echo '{"systemMessage":"✓ Syntax OK: '"$(basename "$file_path")"'"}'
else
  echo '{"systemMessage":"⚠ Syntax error in '"$(basename "$file_path")"':\n'"${msg//\"/\\\"}"'"}'
fi
