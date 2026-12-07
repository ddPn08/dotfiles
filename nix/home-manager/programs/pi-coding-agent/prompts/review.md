---
description: Review current changes via agy (Gemini 4 Neon) before finishing or opening a PR
argument-hint: "[base-ref or focus]"
---
Load and follow the `agy-advisor` skill to run the **Review** phase via `agy` (read-only). Do not modify any files yet.

1. Determine the diff scope before invoking `agy`:
   - If `$1` looks like a git ref/range (e.g. `<base>...HEAD`, `HEAD~1`), use that range.
   - Otherwise inspect `git status --short` and branch history without assuming `origin/main` or `origin/master`; if uncommitted changes and branch commits are both present and the scope is unclear, ask the user.
2. Resume the current task's `agy` `conversation_id` with `-r` if one exists in this session; otherwise start a new `agy` session.
3. Pass the exact diff range, checks already run, and any extra focus (`$ARGUMENTS`) to `agy`, then present the findings concisely to the user.
