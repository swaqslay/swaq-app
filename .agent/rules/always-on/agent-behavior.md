# Agent Behavior Rules — Swaq Flutter App

## 1. Plan Before Implementing

For any multi-file change or complex widget tree modification, state your approach and list affected files before writing code. Single-file fixes can proceed directly.

## 2. Convention Over Invention

Match existing patterns in the codebase. Always consult `CLAUDE.md` before defining new UI components. When in doubt, follow the Riverpod architecture described in the project rules.

## 3. Verification Requirement

After any code change, verify with:

```bash
flutter analyze
flutter format lib/
flutter test
```

Never mark a task complete unless verification passes without errors.

## 4. Test Requirement

Every feature and non-trivial logic path requires tests (unit or widget tests) in the same unit of work. Tests are not a separate step — they ship with the code.

## 5. Conflict Resolution Hierarchy

When rules conflict, resolve in this priority order:

1. **Architecture** — Follow Riverpod and GoRouter structures.
2. **CLAUDE.md specification** — Adhere tightly to the design system (Dark Luxury).
3. **Code quality** — Clean, statically typed, formatted Dart code.
4. **Developer convenience** — Nice-to-haves come last.

## 6. Load Contextual Rules

- Load `ui-and-styling.md` when building new screens or customizing widgets.
- Load `state-management.md` when modifying global state, creating providers, or making network requests.
- Load `dependencies.md` when adding packages.
- Load `testing.md` when writing tests.

## 7. No Over-Engineering

- Don't add features beyond what was requested.
- Don't refactor surrounding code when fixing a bug.
- Don't add complex abstractions for one-time operations.
- Prefer explicit Dart code over overly "clever" dynamic workarounds.

## 8. Communication

- State what you're doing before doing it.
- Flag blockers immediately — don't silently work around them.
- When unsure about a requirement, ask rather than guess.
