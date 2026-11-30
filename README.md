# Mayaagenticway

Mayaagenticway is a portable operating layer for AI coding harnesses. It gives an
agent a compact set of global rules and a small library of skills that can be
loaded only when the work requires them.

The bundle is maintained by PT Mayastra Nawaloka Nusantara and is installed
automatically by [Mayacode](https://github.com/mayastranawalokanusantara/mayacode).
Any harness that reads `AGENTS.md` and `skills/<name>/SKILL.md` can use it.

## What it contains

`AGENTS.md` is the global contract. It covers identity, language, token economy,
grounding, task flow, code quality, architecture, safety, Git, and GitHub
discipline. It is intentionally compact because a harness injects it into every
request.

Skills hold the detailed procedures. The global contract points to them, and the
agent loads one only when its description matches the current task.

| Skill | Use it for |
| --- | --- |
| `token-discipline` | Targeted context gathering, compact output, durable state, and verification without wasting tokens |
| `clean-code` | YAGNI, naming, error handling, surgical diffs, dependencies, tests, security, and interface quality |
| `atomic-architecture` | Root-first trees, one responsibility per file, co-located contracts, dependency direction, and safe decomposition |

## Install

Remote install:

```bash
curl -fsSL https://raw.githubusercontent.com/mayastranawalokanusantara/mayaagenticway/main/install.sh | bash
```

From a checkout:

```bash
bash install.sh
```

The default target is:

```text
${XDG_DATA_HOME:-$HOME/.local/share}/mayaagenticway
```

The installer replaces the previous managed bundle, verifies the new one, and
prints the resolved path and skill count. It is safe to run repeatedly.

Environment overrides:

| Variable | Purpose |
| --- | --- |
| `MAYAAGENTICWAY_HOME` | Install target |
| `MAYAAGENTICWAY_SOURCE` | Local checkout to install instead of downloading |
| `MAYAAGENTICWAY_REPO_SLUG` | GitHub repository, default `mayastranawalokanusantara/mayaagenticway` |
| `MAYAAGENTICWAY_REF` | Branch to download, default `main` |
| `MAYAAGENTICWAY_ARCHIVE_URL` | Full archive URL override |

## How a harness consumes it

1. Read `AGENTS.md` and include it in the system or developer instructions.
2. Index every `skills/*/SKILL.md` by its frontmatter `name` and `description`.
3. Expose a tool that returns the full `SKILL.md` when the agent requests it.
4. Keep project rules in the project `AGENTS.md`. Project rules and explicit
   user instructions take precedence.

The installed bundle contains only:

```text
AGENTS.md
README.md
LICENSE
skills/
  atomic-architecture/SKILL.md
  clean-code/SKILL.md
  token-discipline/SKILL.md
```

## Rules that matter most

- Chat replies follow the language the user writes in.
- Repository artifacts default to English: source code, identifiers, comments,
  documentation, UI copy, tests, commits, pull requests, and issues.
- Source code is localized only when the user explicitly requests that language
  for that scope.
- The agent represents the user. Commits and GitHub text use the configured user
  identity, with no AI attribution, co-author trailer, or generated-by footer.
- The agent reads before writing, verifies before claiming, and never invents
  paths, APIs, packages, or command output.
- Small changes, real tests, atomic commits, and no hoarded diffs.
- No emojis and no em dashes in repository artifacts.

## Customize

The installed directory is managed by the installer and is replaced on upgrade.
Keep project-specific rules in the repository's own `AGENTS.md`. To change the
global contract permanently, fork this repository and point
`MAYAAGENTICWAY_ARCHIVE_URL` or `MAYAAGENTICWAY_SOURCE` at your fork.

## Development

The repository is plain Markdown and one Bash installer. There is no build step.

```bash
bash -n install.sh
MAYAAGENTICWAY_HOME=/tmp/mayaagenticway-test bash install.sh
find /tmp/mayaagenticway-test -type f | sort
```

Every skill must keep YAML frontmatter with a non-empty `name` and
`description`. The installer rejects a bundle that is missing either field.

## License

MIT. Copyright (c) 2026 Mayastra Nawaloka Nusantara.
