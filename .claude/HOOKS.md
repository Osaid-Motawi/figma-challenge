# Claude Code Hooks

This project uses three automated hooks configured in `settings.json` to improve development experience:

## 1. SessionStart Hook

**File:** `health-check.sh`

**When:** Automatically runs when a Claude Code session starts.

**What it does:**
- Checks if the project has a `package.json`
- If dependencies are missing, runs `npm install`
- Runs `npm run lint` (if the script exists)
- Runs `npm run typecheck` (if the script exists)
- Runs `npm run test` (if the script exists)
- Summarizes results with ✅/⚠️ status

**Output:**
- Shows a clear summary of project health in the UI
- Injects results into Claude's context so it knows the state before work starts
- Degrades gracefully: on this static site (no package.json), just reports that no npm tooling exists
- Activates automatically when npm scripts are added later

**Example output:**
```
✅ Project health check passed — no issues.

ℹ No package.json — this is a static site (HTML/CSS).
  Skipped: npm install, lint, typecheck, test (nothing to run).
```

---

## 2. PostToolUse Hook (Syntax Checking)

**File:** `syntax-check.sh`

**When:** Automatically runs after any `Write` or `Edit` tool call (whenever Claude writes/edits a file).

**What it does:**
- Detects `.js`, `.mjs`, `.ts`, `.tsx`, `.jsx` files
- For JavaScript: uses `node --check` to validate syntax
- For TypeScript: uses `tsc --noEmit` to check types (if `tsc` is installed)
- Shows errors if syntax is invalid
- Runs asynchronously (doesn't block the turn, just informs)

**Output:**
- ✓ if syntax is valid
- ⚠️ with error details if syntax/types are broken

**Example:**
```
⚠ Syntax error in config.ts:
error TS2322: Type 'string' is not assignable to type 'number'.
```

---

## 3. PreToolUse Hook (Bash Inspection)

**File:** `bash-inspect.sh`

**When:** Automatically runs before any `Bash` tool call (before Claude runs a shell command).

**What it does:**
- Shows the exact command about to run in the status line
- Detects potentially destructive patterns like:
  - `rm -rf`
  - `git reset --hard`
  - `git push --force`
  - `git clean -f`
- Flags destructive commands with ⚠️ so you can see them coming

**Output:**
```
⚠️ Destructive command detected. Running: git reset --hard HEAD~1
```
or
```
Running: npm test
```

**Note:** This is informational only—it doesn't block execution. It just makes sure you see what's about to happen.

---

## Configuration

All hooks are defined in `.claude/settings.json` under the `hooks` object. Each has:
- A trigger event (`SessionStart`, `PostToolUse`, `PreToolUse`)
- A matcher (for `PostToolUse`/`PreToolUse`: which tools to watch)
- A shell script to run
- A timeout (how long before giving up)
- A status message (shown while running)
- Optional settings like `async: true` (doesn't block the turn)

## Activation

After updating `settings.json`, open `/hooks` in Claude Code (or restart) to reload and activate the hooks. The CLI will show "Ran N hooks" if any hook runs and produces output.
