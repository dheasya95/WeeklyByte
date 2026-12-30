# Repository workflow

## Commit workflow

Use the GitHub Copilot Agent Skill at `.github/skills/commit/SKILL.md` for `/commit`.
The root `opencode.json` also points OpenCode to `.github/skills`, and
`setup/COMMIT_COMMAND.md` delegates the OpenCode `/commit` command to the same skill.

The audit is read-only. It lists paths and Git state without displaying file contents,
diffs, remote URLs, or keylogger log contents. It must present the complete audit and ask
`Commit these files?` before any write operation. Without an explicit affirmative response,
make no changes and do not stage, commit, or push.

After confirmation, the existing workflow commits only already-staged changes, updates
`CHANGELOG.md` with the progression entry, creates the separate
`docs(changelog): record progression for <hash>` commit, and pushes both commits to `origin`.
Never force-push or expose secrets. Never stage the user's files.

The changelog helper remains at
`setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`.
The legacy OpenCode-style skill at
`setup/.agents/skills/commit-progression-changelog-builder/SKILL.md` is retained only as
the migration source and is not active. Keylogger log contents must not be accessed.
