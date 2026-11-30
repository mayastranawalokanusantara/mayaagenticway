---
name: atomic-architecture
description: Build semantic, root-first repository trees with one responsibility per file, co-located contracts, explicit dependency direction, and a 150-line soft cap.
---

# Atomic Architecture

The folder tree is the architecture. A reader should understand the system by
walking the tree before opening a single file. Files stay small because each one
owns one reason to change.

## 1. Core law

- One file, one responsibility. One component, action, service, schema, or
  contract per file.
- The directory structure carries the domain boundaries. Name folders after the
  business capability, not after a framework convention.
- Keep files near a 150-line soft cap. When a file grows past it, extract the
  next responsibility instead of adding another branch.
- Atomic does not mean fragmented. Group tiny related helpers inside a named
  module owned by the same domain. Do not create a file per line.

## 2. Root-first scaffolding

- Start the project at the repository root. Manifests, container files, and
  orchestration scripts live at the root, not inside a wrapper folder such as
  `app/`, `frontend/`, or `my-project/`.
- When a generator insists on a subfolder, hoist its contents, including hidden
  files, to the root before continuing.
- Nested service directories are allowed only when the user explicitly asks for a
  multi-service monorepo.
- Keep generated, vendored, and build output outside the source tree and out of
  version control.

## 3. Reference tree

Adapt the names to the stack. Keep the shape.

```text
src/
  app/                    composition, routing, process entry
  features/
    billing/
      actions/            one use case per file
      components/         UI owned by billing
      contracts/          DTOs, schemas, types for billing
      services/           domain logic and external adapters
      tests/              focused tests and fixtures
  shared/
    ui/                   reusable primitives with no domain knowledge
    lib/                  small generic utilities with real consumers
    config/               typed configuration
```

- `app` composes features. It does not own business rules.
- `features` own their UI, logic, contracts, and tests.
- `shared` contains only code that at least two features actually use.
- A feature exposes a narrow public surface. Other features import that surface,
  not its internal files.

## 4. Co-location

- Put a DTO, validation schema, and its type next to the action or component that
  owns it.
- Put fixtures, factories, and tests next to the unit under test.
- Put a migration next to the schema it changes when the framework supports it.
- Put a feature flag, error type, or constant in the feature that owns it.
- Move code to `shared` only after a second real consumer exists. Speculative
  sharing creates coupling.
- Never create global `types`, `utils`, `helpers`, `common`, or `misc` dumping
  grounds. If a utility is generic, give it a precise module name and a real
  owner.

## 5. Dependency direction

- Dependencies flow inward: `app` depends on `features`, features depend on
  `shared`, and `shared` depends on nothing domain-specific.
- Features must not import another feature's internal files. Use its public
  entrypoint or move the shared concept down.
- Keep the graph acyclic. A cycle is a design error, not an import problem.
- Prefer explicit imports over broad barrel files that hide the graph and create
  cycles.
- Use path aliases such as `@/features/billing` instead of `../../../../`.
- Keep framework code at the edge. Domain logic should not import HTTP, UI, or
  database clients directly.

## 6. Decomposition protocol

When a file needs to split:

1. Name the separate responsibilities in one sentence each.
2. Identify the contract between them.
3. Extract the smallest unit that can be tested independently.
4. Move its tests and fixtures with it.
5. Update imports and remove the old code.
6. Run the focused tests, then the required suite.
7. Commit the extraction before changing behavior.

Do not combine a structural move with a feature change. Review is easier when
each commit has one purpose.

## 7. Decomposition triggers

Split a file when any of these is true:

- It exceeds roughly 150 lines or no longer fits on one screen.
- It has more than one reason to change.
- Its name needs "and", "manager", "processor", or "helpers" to be accurate.
- It mixes transport, validation, domain logic, and persistence.
- It has multiple independent exports that are never used together.
- Tests require extensive setup because the unit does too much.
- A change in one branch repeatedly breaks an unrelated branch.

Do not split when the result is a pile of one-line files with no clear owner.
Extract a concept, not a line count.

## 8. UI structure

- Page, section, component, primitive. Each level owns one visual responsibility.
- A page composes sections. It does not contain every card and modal inline.
- A section owns its layout and data needs. A component owns one interaction.
- A primitive is domain-agnostic and reusable: button, input, dialog, badge.
- Co-locate styles, tests, and fixtures with the component that owns them.
- Keep state at the lowest common owner. Do not lift state to the page because it
  is convenient.
- Never build an 800-line page component. Split by user-visible region first,
  then by behavior.

## 9. Backend structure

- Routes and controllers are thin: validate, authorize, call one use case, map
  the result.
- One action or service owns one use case. It should read as a sequence of domain
  steps.
- Repositories own persistence. Domain logic must not depend on query builders.
- DTOs and schemas live with the use case that accepts them.
- Policies and permission checks live beside the resource they protect.
- Background jobs call the same use case as the synchronous path. Do not fork
  business rules.
- Keep transactions at the use case boundary, not inside every helper.

## 10. Migration safety

- Move code in small steps. Keep the application runnable after each commit.
- Add the new module, update consumers, verify, then delete the old module.
- Do not leave both implementations alive without a removal date.
- Update tests and imports in the same commit as the move.
- Check for dynamic imports, string references, and configuration paths that a
  type checker cannot see.
- Run the full required suite after the final removal.

## 11. Anti-patterns

- `utils.ts`, `helpers.php`, `common.go`, or `misc/` as a home for unrelated code.
- A global `types/index.ts` that every feature imports.
- One giant `services` folder with no domain boundaries.
- Feature folders that import each other's private files.
- Barrel files that re-export the entire world and hide cycles.
- A file split solely to satisfy a line count, with no named responsibility.
- The same helper copied into three features instead of being promoted to
  `shared` after the second real use.
- Architecture diagrams that do not match the actual folder tree.

## 12. Checkpoint

Before declaring the structure done:

- Can a new engineer find a feature by name without opening files?
- Does each file have one reason to change?
- Are contracts and tests beside their owners?
- Is the dependency graph acyclic and pointing inward?
- Are there any dumping grounds left?
- Does the tree match the documented architecture?
- Do the focused tests and the required suite pass?
