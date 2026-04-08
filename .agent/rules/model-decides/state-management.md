# State Management Rules — Swaq Flutter App

## Core Tool: Riverpod

All global and complex feature state is managed via `flutter_riverpod` combined with `@riverpod` annotations (code generation).

## 1. Provider Definitions

- Always prefer using `Notifier` and `AsyncNotifier` (via code generation `@riverpod`) over legacy `StateProvider` or `StateNotifierProvider`.
- Code generation provides better type safety and prevents common mistakes.
- Run `flutter pub run build_runner build --delete-conflicting-outputs` to generate provider code whenever modifying annotated files.

## 2. Separation of Concerns

- **UI (Presentation)**: Should only `ref.watch()`, `ref.read()`, or `ref.listen()`. UI layers must not perform complex logic.
- **Controllers/Notifiers**: Handle UI interaction logic and orchestrate data flow. They communicate with the domain/data layer and mutate state.

## 3. Asynchronous State

- Use `AsyncValue` to handle loading, error, and data states elegantly.
- In the UI layer:
  ```dart
  final data = ref.watch(myDataProvider);
  return data.when(
    data: (value) => SuccessWidget(value),
    loading: () => const ShimmerSettings(),
    error: (e, st) => ErrorWidget(e),
  );
  ```

## 4. Local State

- Use `StatefulWidget` or `flutter_hooks` (if added) for simple transient UI state like animation controllers, text field inputs, or local toggle arrays. Do not bloat Riverpod with minor local UI states that no other component needs.

## 5. Caching & Invalidation

- Use `ref.keepAlive()` or `@Riverpod(keepAlive: true)` thoughtfully to cache expensive computations or fetch calls.
- Use `ref.invalidate()` to clear stale cache forcing a fresh data fetch.
