# Workflow: notes, data and lessons

Every agent (Claude, Codex, Kiro, Kiro Crew) follows this file and shares the same notes.
`<project>` is the repo folder name, or the current folder name. `<task>` is the ticket key or
a short lowercase name agreed with the user (e.g. `login-timeout`).

## Where things go

| What | Where |
|---|---|
| Notes, findings, drafts, scripts and output for a task | `~/tasks/<project>/<task>/` |
| Lessons | `~/tasks/lessons.md` (any project), `~/tasks/<project>/lessons.md` |
| Sensitive data: customer, patient or personal records, prod exports and dumps, vendor files, query results with per-person rows | `~/.sensitive/<project>/<task>/` |
| Secrets a shell function or command reads: tokens, passwords | The Keychain: `secret-set <name>`, read with `$(secret <name>)` inside the function |
| Secrets that must be files: `.env` files, keys, certificates | `~/.secrets/<project>/` |

- If `~/tasks/<project>/README.md` exists, it overrides these places for that project. Read
  it first.
- Lessons and corrections go in the lessons files above, not in an agent's own memory store,
  so every agent sees them.
- Don't scatter task files in `/tmp`, the repo root or `~/Downloads`.
- Scripts read sensitive data and secrets from their own folders. Never copy them into task
  notes, a repo, commit messages or chat. Refer to the path and describe the shape (columns,
  row count) instead.
- Commit a `.env.example` with placeholder values, never the real file.
- Never create, replace, rotate or delete a secret without asking.

## Start of a session

1. Read `~/tasks/lessons.md`, then `~/tasks/<project>/lessons.md` if it exists.
2. If the task has notes (`~/tasks/<project>/<task>/notes.md`), read them and continue from
   **Next**.
3. If the question looks like one an earlier task settled, search `~/tasks/<project>` before
   working it out again.

Don't re-decide what is written down unless the user asks. If something there is now wrong,
fix it.

## While working

For work of 3 or more steps, debugging, or anything that may outlast this session, keep
`notes.md` in the task folder. Create it when the work starts. Update it after each finding,
not at the end. It is working state for the next session, not a log: revise in place.

- **Goal**: what done looks like.
- **Status**: where things stand, dated.
- **Known**: confirmed facts, each with evidence (file:line, command, output file).
- **Ruled out**: what was checked and why it isn't the answer.
- **Decisions**: date, decision, who made it, why. Record each one when it is made, and
  follow recorded decisions unless the user reopens them.
- **Open questions**: what is unknown and who can answer it.
- **Next**: the exact next steps, so a new session can start on step one.

If the task folder is in a git repo that holds only notes (no project code), commit that
task's folder after each update with a message saying what changed. This is the only case
where committing without being asked is expected. Never push or rewrite history there, and
never commit notes into a project's code repo.

## Lessons

- **When the user corrects you**, add one line: what went wrong, then the rule that prevents
  it. Use the project file when it only applies there, the general file otherwise, and the
  task's notes when it only applies to that task. Apply it straight away.
- **Before adding**, look for a lesson on the same thing and sharpen it instead.
- **At the end of a task**, take one pass over the lessons you read: fix or delete any that
  were wrong or got in the way, and move project lessons that turned out to apply elsewhere
  to the general file.
- **Keep each file under about 40 lines**, grouped by topic. Merge similar lessons as it grows.
- **When a general lesson has held for a while** and belongs in every session, suggest moving
  it into CLAUDE.md. Ask first.
- Never write secrets or sensitive data into lessons or notes.
