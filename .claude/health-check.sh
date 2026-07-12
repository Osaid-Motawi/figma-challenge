#!/usr/bin/env bash
# Project health check — runs automatically at Claude Code session start.
# Safe on any project: only runs npm steps that actually exist.
set -uo pipefail
cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || cd .

LOGDIR="${TMPDIR:-/tmp}"
lines=()
issues=()
add() { lines+=("$1"); }

if [ ! -f package.json ]; then
  add "ℹ No package.json — this is a static site (HTML/CSS)."
  add "  Skipped: npm install, lint, typecheck, test (nothing to run)."
else
  # 1. Install dependencies if missing
  if [ ! -d node_modules ]; then
    add "📦 node_modules missing — running 'npm install'..."
    if npm install >"$LOGDIR/hc_install.log" 2>&1; then
      add "✓ Dependencies installed."
    else
      add "✗ 'npm install' failed:"
      add "$(tail -n 15 "$LOGDIR/hc_install.log")"
      issues+=("install")
    fi
  else
    add "✓ Dependencies already present."
  fi

  # helper: does package.json define this script?
  has_script() { node -e "process.exit((require('./package.json').scripts||{})['$1']?0:1)" 2>/dev/null; }

  # 2-4. lint, typecheck, test — run only if defined
  for step in lint typecheck test; do
    if has_script "$step"; then
      add "▶ Running 'npm run $step'..."
      if npm run "$step" >"$LOGDIR/hc_$step.log" 2>&1; then
        add "✓ $step passed."
      else
        add "✗ $step failed:"
        add "$(tail -n 20 "$LOGDIR/hc_$step.log")"
        issues+=("$step")
      fi
    else
      add "– No \"$step\" script in package.json — skipped."
    fi
  done
fi

# 5. Summary
if [ ${#issues[@]} -eq 0 ]; then
  status="✅ Project health check passed — no issues."
else
  status="⚠️ Health check found issues in: ${issues[*]}"
fi

body="$status

$(printf '%s\n' "${lines[@]}")"

# Emit JSON: systemMessage shows the user; additionalContext feeds it to Claude.
HC_MSG="$body" node -e '
  const m = process.env.HC_MSG;
  console.log(JSON.stringify({
    systemMessage: m,
    suppressOutput: true,
    hookSpecificOutput: { hookEventName: "SessionStart", additionalContext: m }
  }));
' 2>/dev/null || printf '%s\n' "$body"
