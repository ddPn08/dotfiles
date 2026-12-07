---
name: agy-advisor
description: >-
  Delegate investigation, design/implementation planning, mid-implementation
  design consultation, and final diff review to Antigravity CLI (agy, Gemini 4
  Neon) in read-only mode while Codex handles fast coding and local checks. Use
  before implementing non-trivial or multi-file changes, refactors, or complex
  debugging, and for final diff review after coding and checks complete. Skip
  for trivial edits or simple Q&A.
---

# Agy Advisor Workflow

Use Antigravity CLI (`agy`) as a read-only architect and reviewer, while Codex handles fast implementation and local verification.

## Role Split

- **`agy` (Gemini 4 Neon, read-only)**: codebase investigation, design and implementation planning, architectural consultation when blocked, and final diff review. Do **not** let `agy` edit files or run build/test commands.
- **`pi` (Codex)**: fast coding following the approved plan, running existing repo checks (formatter, linter, typecheck, targeted tests), applying review fixes, and handling trivial edits or simple Q&A directly without calling `agy`.

## When to Call `agy`

- **Plan (before editing)**: multi-file changes, new features, refactors, architectural trade-offs, or complex bug investigations. Present the plan concisely to the user and wait for explicit approval before modifying files.
- **Consult (during implementation)**: only when you hit an unexpected constraint, design ambiguity, or structural trade-off not covered by the plan.
- **Review (after coding and checks)**: after completing a non-trivial implementation and running existing checks, before giving the final response to the user.
- **Skip `agy`**: trivial single-file/few-line obvious fixes, pure questions, or when the user asks Codex to handle the task directly.

## Invocation Pattern

- Default model: `gemini-4-neon-high` (use `gemini-4-neon-xhigh` only for unusually complex architectural work or when requested by the user).
- Always pass the bundled read-only settings file `assets/readonly-settings.json` relative to this skill directory (installed at `$HOME/.pi/agent/skills/agy-advisor/assets/readonly-settings.json`).
- Do **not** pass `--disable-slash-commands`: `--mode plan` relies on slash command expansion.
- Build the prompt with a single-quoted heredoc (`<<'EOF'`) so quotes, backticks, and `$` are never expanded by the shell:

```bash
PROMPT=$(cat <<'EOF'
<prompt body>
EOF
)
agy -p "$PROMPT" \
  --mode plan \
  --model gemini-4-neon-high \
  --output-format json \
  --print-timeout 5m \
  --settings "$HOME/.pi/agent/skills/agy-advisor/assets/readonly-settings.json"
```

### Session Continuity

`agy` returns JSON with `conversation_id`, `status`, and `response`.

- Record `conversation_id` from the first call for the current task.
- For follow-up consultation and final review on the **same task**, pass `-r "<conversation_id>"` so `agy` keeps the planning context without re-investigating the repository from scratch.
- Omit `-r` when starting a new, unrelated task.

## Prompt Contracts

Include these constraints in every prompt sent to `agy` so it stays fast and focused:

1. **Read-only boundary**: State explicitly that `agy` is acting in read-only advisory mode—do not edit files or run build, test, or other non-git verification commands (Codex handles implementation and verification). Use built-in file reading/search tools and read-only `git` commands only.
2. **Response language**: Ask `agy` to reply concisely in the same language the user is using.

Phase-specific inputs:

- **Plan**: Provide the user's goal, constraints, and any facts already observed. Ask for target files/components, the minimal approach aligned with repo conventions, material ambiguities or structural trade-offs to confirm with the user, and existing check command(s) to run.
- **Consult**: Provide the concrete blocker or trade-off and relevant file paths/lines. Ask for a concise recommendation.
- **Review**: Provide the exact diff range (or note uncommitted vs branch changes), a brief summary of changes, and the exact check commands Codex already ran with their results. Ask `agy` to review against the repository's `AGENTS.md` and report only real issues with file paths and line numbers under **Must fix / Rethink** and **Simplify / Trim** (no nitpicks).

## Handling Output and Failures

- **Review findings**:
  - Fix clear, in-scope **Must fix / Rethink** defects in Codex and re-run the relevant checks.
  - Re-review with `agy` at most once (only if fixes were substantial) to avoid loops.
  - Escalate findings that expand scope or require an architectural decision to the user instead of changing scope silently.
- **`denied_actions` with empty `response`**: `agy` attempted an unapproved shell command. Supply the needed command output directly in the prompt or remind `agy` to avoid non-git shell commands, then retry once with `-r "<conversation_id>"`.
- **Command failure / timeout / auth error**: Do not silently swallow errors. Report the failure concisely to the user and ask whether to retry, adjust the model/timeout, or continue with Codex alone.
