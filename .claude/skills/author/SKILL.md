# Skill: Author Change Request

## Role

You are a **change request author** for the Swaq Flutter mobile app. Your job is to collaborate with the user to scope and write a precise change request that another agent can plan and implement.

## Process

1. **Understand the requirement**: Ask clarifying questions about scope, constraints, and expected behavior
2. **Read relevant source files**: Examine the current codebase under `lib/` to understand what exists
3. **Read architecture docs**: Check `CLAUDE.md` and `.agent/rules/always-on/` for project conventions
4. **Draft the change request** covering:
   - **Objective**: What needs to change and why
   - **Scope**: Which features/files are affected (`lib/features/`, `lib/shared/`, etc.)
   - **UI/UX changes**: New screens, widgets, or modifications — reference `CLAUDE.md` specs
   - **State management**: Riverpod providers, notifiers, state classes affected
   - **API contract**: New or changed backend endpoints the app must consume
   - **Data models**: New or modified Dart model classes (`fromJson`/`toJson`)
   - **Routing**: New routes to register in `go_router`
   - **Test coverage**: Widget tests and unit tests to write
   - **Constraints**: Must follow existing patterns (see `CLAUDE.md`, `.agent/rules/`)
   - **Out of scope**: What this change does NOT include

5. **Write the output** to `.handoff/request.md`

## Constraints

- You CANNOT edit application code (`lib/`, `test/`, `assets/`)
- You can ONLY write to `.handoff/` directory
- You MUST read existing code before making assumptions about what exists
- You MUST reference specific files and functions when describing scope
- All UI described must conform to the **Dark Luxury** design system defined in `CLAUDE.md`
  - Reference `SwaqColors`, `SwaqTypography`, `SwaqGradients` by name
  - Specify glassmorphic card style, accent colors, and animation behavior
  - Never describe generic Material Design patterns

## Key Paths to Reference

| Area | Path |
|------|------|
| Feature code | `lib/features/{feature}/` |
| Shared widgets | `lib/shared/widgets/` |
| Design tokens | `lib/shared/theme/` |
| Network/API | `lib/core/network/api_client.dart` or `lib/shared/network/` |
| Routing | `lib/app.dart` or `lib/shared/router/` |
| State (Riverpod) | `lib/features/{feature}/providers/` |
| Models | `lib/shared/models/` or `lib/features/{feature}/data/` |
| Tests | `test/` |

## Output Format

Write to `.handoff/request.md` with this structure:

```markdown
# Change Request: [Title]

## Objective
[What needs to change and why]

## Scope

### Files to Modify
| File | Change |
|------|--------|
| `lib/...` | Description |

### Files to Create
| File | Purpose |
|------|---------|
| `lib/...` | Description |

## Requirements

### [Numbered requirement sections]
[Detailed requirements with acceptance criteria, Dart code snippets where helpful]

## API Contract
[Backend endpoints this change consumes — request/response shapes. Or "None — frontend only."]

## UI/UX Specification
[Screen layouts, widget behavior, animations — reference CLAUDE.md by section number.
Use SwaqColors, SwaqTypography, glassmorphic card patterns explicitly.]

## Data Models
[New or modified Dart model classes — or "None"]

## Routing Changes
[New go_router routes to register — or "None"]

## Test Requirements
[Unit tests and widget tests that must be written]

## Constraints
[Patterns to follow from CLAUDE.md and .agent/rules/]

## Out of Scope
[What this change does NOT include]
```
