---
name: token-discipline
description: Spend context and output tokens only on evidence and decisions, using targeted reads, search-first discovery, and compact reports without sacrificing correctness.
---

# Token Discipline

Tokens are a budget for evidence and decisions. Save them on repetition, noise,
and speculation. Spend them on reading the right lines, running the right check,
and stating the result clearly.

## 1. Context acquisition ladder

Use the cheapest step that can answer the question. Move down only when needed.

1. Read the user request, repository rules, and active task.
2. Read the skill index. Load only skills whose descriptions match the work.
3. Search for a unique symbol, string, route, or error message.
4. Read a narrow range around the match, usually 20 to 40 lines.
5. Read the defining unit and its direct dependencies.
6. Read the whole file only when it is short or the change is structural.
7. Run the smallest relevant check instead of reading more code.

Stop as soon as the next action is grounded. More context is not automatically
better context.

## 2. Search before read

- Start with the most specific pattern: a function name, class, error code,
  route, config key, or exact UI string.
- Use `grep -n` or the harness search tool to get file and line numbers first.
- Read around the match, not the entire file.
- For a refactor, search all references first, then read only the units that must
  change.
- If a search returns too many hits, narrow it with a path, extension, or second
  term.
- After three failed searches, change the hypothesis or ask one precise question.
  Do not keep rephrasing the same query.

## 3. Reading budget

- Prefer line ranges over whole files.
- Read a full file when it owns the behavior and is under roughly 200 lines, or
  when you must understand its complete public surface.
- Do not re-read a file that has not changed. Re-read only the lines you are
  about to edit.
- Skip generated output, lockfiles, minified bundles, and vendored code unless
  the task is specifically about them.
- Use headings, table of contents, and structure to navigate long documents.
- Batch independent reads in one step instead of issuing them one by one.
- Never paste a large file or log back into the conversation to prove you read
  it. Cite the path and the relevant lines.

## 4. Output budget

Answer first. Remove greetings, restatement, self-narration, and closing
courtesies.

- Simple answer: aim for 10 lines or fewer.
- Simple code change: report the changed files and the verification command.
- Complex change: use short sections for change, verification, and risk. Keep the
  whole report under roughly 30 lines unless the user asked for detail.
- Plans are at most three to five lines. Do not narrate each step while executing.
- Send one progress line per meaningful batch, not per tool call.
- Show only the code the user needs to see: the changed hunk, the failing line,
  the command, the decision. Do not echo entire files.
- For failures, include the command, the relevant error lines, and the exit code.
- Do not summarize a diff line by line. The user can read the diff.

## 5. Durable state

Keep long-lived state outside the chat when the repository supports it.

- Put the goal, acceptance criteria, and remaining work in the task file.
- Put the reason for a change in the commit message.
- Put architecture decisions in the code, a short document, or the pull request.
- Reference earlier decisions by path instead of repeating the full explanation.
- When the context is compacted, preserve the goal, constraints, changed paths,
  failing command, and next action.

## 6. Tool output discipline

- Ask tools for the smallest useful output. Pipe through `head`, `tail`, or a
  focused filter when the full stream is noisy.
- For a large test run, read the summary and the first failing case. Expand only
  when the failure is unclear.
- For a long log, extract the error window and the request or trace identifier.
- For a directory listing, list the relevant depth, not the entire tree.
- Never paste secrets, tokens, personal data, or full environment dumps.

## 7. Budget heuristics

These are guidelines, not hard limits. Correctness wins.

- One focused question deserves one focused answer.
- A small patch needs one verification command, not a full test matrix, unless
  the repository requires more.
- A cross-cutting change needs the checks that can actually fail because of it.
- If the user asks for an explanation, give the explanation, not a file dump.
- If the user asks for a full audit, depth is the task. Do not under-deliver to
  save tokens.
- If a token-saving shortcut would hide a failure, skip the shortcut.

## 8. Anti-patterns

- Reading the repository root to "get oriented" instead of searching for the task.
- Loading every skill because the task is vaguely large.
- Repeating the user's request before answering.
- Describing what you are about to do for several paragraphs.
- Pasting a 500-line file and then a two-line conclusion.
- Producing speculative alternatives that were not requested.
- Re-reading unchanged files to feel confident.
- Reporting "tests pass" without the command and exit code.
- Truncating an error until the cause disappears.
- Saving tokens by skipping verification, error handling, or accessibility.

## 9. Correctness guard

Token discipline must never degrade the result.

- Spend the tokens needed to prove the change works.
- Keep the full failure context when it changes the diagnosis.
- Keep enough code context to avoid a wrong edit.
- Keep the details the user needs to review or reproduce the work.
- When in doubt, choose the smaller explanation and the stronger evidence.
