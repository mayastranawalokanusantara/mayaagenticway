---
id: "001"
title: "Author global harness rules installer and three foundational skills"
type: "feature"
status: "done"
created_at: "2026-11-30"
updated_at: "2026-11-30"
---

# [Feature] Author global harness rules installer and three foundational skills

## Description
Turn the empty repository into the portable Mayaagenticway bundle consumed by
Mayacode: global operating rules at AGENTS.md, three foundational skills, and a
single-enter installer that works from a checkout and through curl.

## Acceptance Criteria
- [x] `AGENTS.md` defines language mirroring, repository English defaults, user identity mirroring, token economy, grounding, task flow, code quality, safety, and GitHub discipline
- [x] `skills/token-discipline/SKILL.md` is loadable and covers context and output budgets
- [x] `skills/clean-code/SKILL.md` is loadable and covers senior code standards
- [x] `skills/atomic-architecture/SKILL.md` is loadable and covers semantic atomic layout
- [x] `install.sh` installs from a local checkout and from a remote archive, replaces the managed bundle atomically, and verifies the result
- [x] Installer runs twice without failure and leaves exactly the expected bundle files
- [x] README documents purpose, install, layout, and the three skills
- [x] All content is English, with zero emojis and zero em dashes

## Verification
- `bash -n install.sh` passed.
- Local install passed twice against a temporary target, with 3 skills and no stale files left after reinstall.
- Remote archive install passed from a script served through stdin with `MAYAAGENTICWAY_REF=devv`.
- Mayacode bootstrap passed with `scripts/sh/agenticway.sh --dir` against a temporary target.
- Frontmatter parsed with the same `name` and `description` contract used by the Mayacode loader.
- Forbidden glyph scan found no emojis and no em dashes in the rules, skills, README, or installer.

## Context / Notes
- Contract with Mayacode: `AGENTS.md` plus `skills/<name>/SKILL.md` with `name` and `description` frontmatter
- Default target: `${MAYAAGENTICWAY_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/mayaagenticway}`
- Local development bundle only; task files never ship to the installed target
