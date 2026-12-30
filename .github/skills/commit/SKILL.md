---
name: commit
description: Run a read-only repository audit, ask for explicit confirmation, then preserve the existing staged commit, separate changelog commit, and push workflow.
---

# Commit

Use this skill for `/commit`. It combines the repository audit with the existing
`commit-progression-changelog-builder` staged-change, changelog, and push workflow.

## Absolute safety rules

- The audit is read-only. Never modify, stage, commit, push, reset, checkout,
  clean, restore, stash, or write files during the audit.
- Never display file contents, Git diffs, remote URLs, credentials, secrets,
  environment-variable values, keylogger log contents, or device serials.
- Never automatically modify, stage, commit, or push. The only write operation
  allowed is the existing commit workflow after the user explicitly confirms
  `Commit these files?`.
- Never read keylogger log contents. Report only whether a `.log` file exists
  and explicitly state that its contents were not read.
- Never force-push.
- Never commit `android/local.properties`, credentials, secrets, or generated
  binaries unless the user explicitly instructs otherwise.
- Wait for explicit affirmative confirmation before any write operation.

## Phase 1: Read-only repository audit

Run all checks without changing the repository. Do not use `git add`, `git commit`,
`git reset`, `git checkout`, `git clean`, `git restore`, `git stash`, `git push`,
file writes, or commands that read file contents.

### 1. Print requested files

Print paths inside:

- `Source-Code/`
- `apk/`
- `assets/`
- `setup/`

Exclude `.dart_tool/`, `build/`, `.idea/`, `*.iml`, and
`android/local.properties`. Use directory enumeration only. Print paths, not
file contents. If a directory does not exist, report `MISSING`. If it exists but
has no included files, report `EMPTY`.

### 2. Check required tools and configuration

Show one status for each required item:

- `Flutter: PASS/MISSING` — installation and runnable `flutter --version`.
- `Git: PASS/MISSING` — installation and runnable `git --version`. Check
  configuration status without printing `user.name`, `user.email`, or credential
  helpers. Git commit configuration is PASS only when `user.name` and
  `user.email` are configured.
- `Python: PASS/MISSING` — installation and runnable `python --version`.
- `ADB: PASS/MISSING` — installation and runnable `adb version`. Do not print
  device serials. If device availability is required, check `adb devices` and
  report only PASS/MISSING.
- `OpenCode: PASS/MISSING` — installation and configuration. Check
  `opencode --version` and the root `opencode.json`/commit command configuration
  without printing credentials or config values.

For each MISSING item, state the missing installation or configuration condition.
Do not attempt installation or configuration.

### 3. Verify repository audit prerequisites

Verify that the repository is readable and that Git can report branch, remote,
staged, unstaged, and untracked state. Do not read file contents or diffs.

### 4. Check Git state

Report:

- Current Git branch.
- Whether `origin` exists. Never print the remote URL.
- Staged files (`git diff --cached --name-only`).
- Unstaged files (`git diff --name-only`).
- Untracked files (`git ls-files --others --exclude-standard`).
- Whether `CHANGELOG.md` is staged or unstaged.
- Whether `android/local.properties` is staged or unstaged.
- Whether a keylogger `.log` exists under
  `setup/keylogger/Windows/logs/`. Never read its contents.

If Git is unavailable or the repository cannot be queried, report `MISSING` and
continue the rest of the audit where possible.

### 5. Display complete audit report

Present one complete report containing:

- Included file paths from the four requested directories.
- Tool/configuration statuses.
- Branch and origin status.
- Staged, unstaged, and untracked files.
- `CHANGELOG.md` state.
- `android/local.properties` state.
- Keylogger log existence only, with `contents not read`.
- Any audit errors or missing directories.

Do not omit requested sections. Do not show sensitive values.

### 6. Ask for explicit confirmation

After the complete report, ask exactly:

`Commit these files?`

Wait for an explicit affirmative response. Accept only an explicit affirmative
answer such as `yes`, `y`, or `confirm`. A non-answer, refusal, unclear response,
or negative response ends the workflow. Do not stage, modify, commit, or push.

## Phase 2: Existing commit workflow after confirmation

Only after explicit affirmative confirmation:

1. List the staged files briefly and ask:
   `What commit message would you like to use for this commit?`
   Wait for the user's reply before committing.
2. Preserve the existing staged-file behavior:
   - Commit only files already staged.
   - Never stage files on the user's behalf.
   - Never commit unstaged or untracked files.
   - Ensure `CHANGELOG.md` is unstaged so it stays in its own commit.
   - Use `git commit -m "<user_commit_message>"`.
   - Capture the new commit hash and current IST timestamp.
3. Preserve the existing changelog behavior:
   - Prepend a progression entry immediately below the `---` divider under
     `# Changelog`.
   - Include old/new hash progression, timestamp, commit message, and
     `### Progression Summary`.
   - Include `### Keylogger Report`.
   - The Keylogger Report must be privacy-safe because log contents are never
     read. Use 3-4 plain-English lines such as:
     `A keylogger log exists for this session.`
     `Keylogger log contents were not read.`
     `No keylogger content was used in this changelog entry.`
     `The commit summary is based only on the staged Git changes.`
   - If no `.log` exists, report that no keylogger log was found and contents
     were not read.
   - Preserve the existing helper script:
     `setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`
   - The helper may be invoked with `--from-git`, `--summary`, and
     `--keylog-comparison`. Do not pass keylogger contents.
   - Never use `--auto-commit` or `--auto-push` unless the user separately
     confirms those write operations. The normal workflow may perform the
     separate changelog commit and push only after the exact confirmation
     prompt.
4. Create the separate changelog commit:
   `git add CHANGELOG.md`
   `git commit -m "docs(changelog): record progression for <new_commit>"`
5. Push both commits:
   `git push -u origin HEAD`
   Never force-push.
6. Report primary commit hash, changelog commit hash, push status, added changelog
   section, and any errors.

## Existing commit chain

Preserve:

`<old_commit_a> --> <old_changelog_commit_a> --> <new_commit> --> <new_changelog_commit>`

Resolve previous hashes from `HEAD` and `HEAD~1` when `HEAD` is a changelog commit.
If a prior changelog commit exists, format progression as:

`<old_commit_a> --> <old_changelog_commit_a> --> <new_commit>`

## Changelog entry format

Preserve the existing entry structure:

```markdown
## [<new_commit>] - <YYYY-MM-DD HH:MM:SS IST>

- **Progression**: `<old_commit_a>` --> `<new_commit>`
- **Old Commit Hash**: `<old_commit_a>`
- **New Commit Hash**: `<new_commit>`
- **Timestamp (IST)**: `<YYYY-MM-DD HH:MM:SS IST>`
- **Commit Message**: `<user_commit_message>`

### Progression Summary
<3-4 plain-English lines summarizing staged changes.>

### Keylogger Report
<3-4 privacy-safe lines; no keylogger contents read.>

---
```

The existing helper script remains the preferred way to update `CHANGELOG.md`.
The helper's `--auto-commit` and `--auto-push` options are not required for the
normal workflow because the skill keeps the confirmation and commit-message
gates visible.
