---
id: "001"
title: "Author global harness rules installer and three foundational skills"
type: "feature"
status: "in-progress"
created_at: "2026-11-30"
updated_at: "2026-11-30"
---

# [Feature] Author global harness rules installer and three foundational skills

## Description
Turn the empty repository into the portable Mayaagenticway bundle consumed by
Mayacode: global operating rules at AGENTS.md, three foundational skills, and a
single-enter installer that works from a checkout and through curl.

## Acceptance Criteria
- [ ] `AGENTS.md` defines language mirroring, repository English defaults, user identity mirroring, token economy, grounding, task flow, code quality, safety, and GitHub discipline
- [ ] `skills/token-discipline/SKILL.md` is loadable and covers context and output budgets
- [ ] `skills/clean-code/SKILL.md` is loadable and covers senior code standards
- [ ] `skills/atomic-architecture/SKILL.md` is loadable and covers semantic atomic layout
- [ ] `install.sh` installs from a local checkout and from a remote archive, replaces the managed bundle atomically, and verifies the result
- [ ] Installer runs twice without failure and leaves exactly the expected bundle files
- [ ] README documents purpose, install, layout, and the three skills
- [ ] All content is English, with zero emojis and zero em dashes

## Context / Notes
- Contract with Mayacode: `AGENTS.md` plus `skills/<name>/SKILL.md` with `name` and `description` frontmatter
- Default target: `${MAYAAGENTICWAY_HOME:-${XDG_DATA_HOME:-$HOME/.local/share}/mayaagenticway}`
- Local development bundle only; task files never ship to the installed target
