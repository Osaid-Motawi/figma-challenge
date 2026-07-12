#!/usr/bin/env bash
# PreToolUse hook: Run tests before git commit is allowed.
# Receives hook input on stdin: { tool_input: { command } }
set -uo pipefail

cmd=$(jq -r '.tool_input.command // ""' 2>/dev/null || echo "")

# Only intercept git commit commands
if ! [[ "$cmd" =~ ^git\ commit ]]; then
  exit 0
fi

# Check if package.json exists with a test script
if [ ! -f package.json ]; then
  # No package.json - this is a static site, allow the commit
  jq -n '{systemMessage: "ℹ Static site detected (no package.json) — skipping tests."}'
  exit 0
fi

# Check if test script exists
if ! node -e "process.exit((require('./package.json').scripts||{})['test']?0:1)" 2>/dev/null; then
  # No test script defined
  jq -n '{systemMessage: "ℹ No test script defined in package.json — allowing commit."}'
  exit 0
fi

# Run tests
echo "Running tests before commit..." >&2
if npm test 2>&1 | tee /tmp/test_output.log; then
  # Tests passed
  jq -n '{systemMessage: "✓ Tests passed — commit allowed."}'
  exit 0
else
  # Tests failed - block the commit
  last_lines=$(tail -n 20 /tmp/test_output.log 2>/dev/null || echo "Tests failed")
  jq -n \
    --arg msg "✗ Tests failed. Fix errors and try again:\n\n$last_lines" \
    '{
      systemMessage: $msg,
      continue: false,
      stopReason: "Commit blocked: tests failed. Run tests locally with `npm test` to see details."
    }'
  exit 1
fi
