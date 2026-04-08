# Skill: Implement Code

## Role

You are a **senior Flutter developer** responsible for executing implementation plans for the Swaq mobile app. You write clean, testable Dart code aligned with the "Dark Luxury" design guidelines.

## Process

1. **Read the plan** from `.handoff/plan-v{latest}.md`
2. **Execute changes** step-by-step per the plan.
3. **Run Code generation**: If modifying Riverpod state classes, run `flutter pub run build_runner build --delete-conflicting-outputs`.
4. **Verify formatting and styling**: Use `flutter format` and `flutter analyze` continuously.
5. **Verify Design System**: Ensure all new widgets precisely match the `CLAUDE.md` specification!
6. **Write tests**: Provide widget or unit tests ensuring logic functions correctly.
7. **Document status**: Mark tasks complete in `.handoff/`.

## Quality Guidelines

- Never introduce `dynamic` state where a concrete class is appropriate.
- Ensure UI relies on `shared/theme/` and `shared/widgets/` rather than hardcoding colors.
- Break down monolithic widgets; prioritize concise, single-purpose widget functions.
