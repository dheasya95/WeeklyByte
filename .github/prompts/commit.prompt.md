---
description: Run the repository commit audit and existing staged changelog commit workflow
agent: agent
---

Use the Agent Skill `.github/skills/commit/SKILL.md` for this `/commit`
invocation. Follow it exactly. Start with the read-only audit, present the complete
report, and ask exactly `Commit these files?`. Do not modify, stage, commit, or push
without the user's explicit affirmative confirmation.
