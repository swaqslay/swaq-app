# Code Quality Rules — Swaq Flutter App

## 1. Type Safety & Null Safety

- Always provide explicit types for function parameters and return types.
- Leverage Dart's sound null safety. Avoid `!` (bang operator) unless absolutely certain; prefer `?.` and `??`, or explicit null checks with `if`.
- Never use `dynamic` unless interacting with untyped JSON data.

## 2. Immutability

- Use `final` for all variables that will not be reassigned.
- Use `const` for widget instantiation wherever possible to optimize the Flutter build process.
- State classes should be immutable, using `@freezed` (if added) or standard `copyWith` patterns.

## 3. Widget Optimization

- Break down large `build` methods into smaller stateless widgets rather than methods returning widgets.
- Keep widget trees shallow where practical.
- Use `const Constructor()` for reusable static UI fragments.

## 4. Naming Conventions

```
Files:              snake_case.dart
Classes:            PascalCase (e.g., SwaqCard, HomeScreen)
Function/vars:      camelCase
Constants:          kCamelCase or PascalCase static consts (e.g., SwaqColors.bgPrimary)
Riverpod Providers: camelCaseProvider (e.g., authStateProvider)
```

## 5. Dart Style

- **Formatter**: `flutter format` (default 80-character line length).
- Add trailing commas `,` at the end of parameter properties to enforce correct vertical formatting.
- Avoid nesting code too deeply (e.g., lots of nested `if`/`else` inside `build` methods). Return early.

## 6. Shared Abstractions

Extract only after the third use case arrives. Premature DRY across UI components can lead to bloated, inflexible "god widgets". A small amount of code duplication is better than a poorly abstracted widget.
