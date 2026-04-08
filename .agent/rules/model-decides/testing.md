# Testing Rules — Swaq Flutter App

Load this file when writing tests or working on code that requires test coverage.

## 1. Ship Tests With Code

Every core logic flow and critical widget requires tests.

## 2. Unit Testing

- Business logic, formatters, and Riverpod Notifiers should be extensively unit tested using `flutter_test`.
- Structure tests inside `test/` mimicking the directory layout of `lib/`.
- Use `ProviderContainer` to mock and test Riverpod providers in isolation without a UI context.

## 3. Widget Testing

- Test critical UI interactions (button clicks, form inputs).
- Use `ProviderScope(overrides: [...])` to provide mocked initial states or mock repositories to bypass network calls in UI tests.
- Ensure `pumpAndSettle` is used properly for animations, or disable animations temporarily in testing if they cause frame timeouts.

## 4. Mocking Dependencies

- Instead of making real HTTP/Dio calls or reading from real secure storage, inject mock classes.
- Create mock implementations of data repositories. A mock class implementing an interface or expanding `Mock` (via `mockito` or `mocktail`) is suitable.

## 5. Running Tests

```bash
flutter test
```

## 6. Assertion Focus

Assert on the observable resulting state or what renders on the screen (e.g. `find.text()`, `find.byType()`), not on the internal tracking properties of widgets.
