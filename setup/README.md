# Project Template Setup

Reusable Flutter project template setup with a GitHub Copilot commit skill, a Windows
keylogger, a changelog helper, and a ready-to-paste build prompt.

## Folder contract

| Folder | Purpose |
|---|---|
| `.github/skills/commit/` | The active GitHub Copilot Agent Skill for `/commit`. |
| `.github/prompts/commit.prompt.md` | Registers `/commit` as a Copilot Chat prompt command. |
| `setup/` | Commit instructions, changelog helper, keylogger source and logs. |
| `apk/` | Release APKs copied here after `flutter build apk --release`. |
| `Source-Code/` | The Flutter application. |
| `assets/` | Screenshots and store-listing assets. |

## The `/commit` skill

The active skill is `.github/skills/commit/SKILL.md`, in GitHub Copilot's Agent Skills
format. The prompt file `.github/prompts/commit.prompt.md` registers `/commit` in
GitHub Copilot Chat. Type `/commit` in Copilot Chat to invoke it.

The skill runs a read-only audit first, prints the requested files and Git/tool state,
and asks `Commit these files?` before any write. Without an explicit affirmative answer
it does not modify, stage, commit, or push.

After confirmation, it preserves the existing staged-file commit, separate `CHANGELOG.md`
progression commit, and push to `origin`. It never displays secrets or keylogger log contents.
The existing helper remains at
`setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py`.

The legacy OpenCode-style skill at
`setup/.agents/skills/commit-progression-changelog-builder/SKILL.md` is retained only as
the migration source and is not active. The root `opencode.json` points OpenCode to
`.github/skills`, and `setup/COMMIT_COMMAND.md` delegates the OpenCode `/commit` command
to the same skill.

## Helper script

Run from the repository root:

```powershell
python setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py `
  --changelog CHANGELOG.md --from-git `
  --keylog-dir setup/keylogger/Windows/logs `
  --summary "<3-4 line summary>" `
  --keylog-comparison "<3-4 line keylogger report>" `
  --auto-commit --auto-push
```

The normal `/commit` workflow keeps the confirmation and commit-message gates visible;
the helper's auto commit/push options are not required.

## Keylogger

`setup/keylogger/Windows/klog_main.cpp` is a low-level Windows keyboard hook. It is source
only. The commit workflow reports only whether a `.log` exists and never reads or displays
its contents.

```powershell
cd setup\keylogger\Windows
.\build.ps1
.\run.ps1
.\check.ps1
```

`*.log` is ignored, so session logs stay local; `setup/keylogger/Windows/logs/.gitkeep`
keeps the directory in the repository. `android/local.properties` is machine-specific
and ignored.
