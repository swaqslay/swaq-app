# Architecture Rules — Swaq Flutter App

## Tech Stack

- **Framework**: Flutter (Dart >= 3.8)
- **State Management**: Riverpod (`flutter_riverpod`, `riverpod_annotation`)
- **Routing**: go_router
- **Networking**: Dio
- **Storage**: shared_preferences, flutter_secure_storage

## Project Structure

```
swaq_app/
├── lib/
│   ├── main.dart
│   ├── app.dart                    # MaterialApp setup, themes, routes provider
│   ├── features/                   # Feature-first architecture
│   │   ├── auth/                   # E.g., Authentication feature
│   │   │   ├── data/               # Repositories, DTOs
│   │   │   ├── domain/             # Entities, simple business logic
│   │   │   └── presentation/       # Screens, widgets, controllers
│   │   └── dashboard/
│   ├── shared/                     # Reusable across features
│   │   ├── theme/                  # Colors, Typography from CLAUDE.md
│   │   ├── widgets/                # Reusable UI (SwaqCard, etc.)
│   │   ├── network/                # Dio client configuration
│   │   └── utils/                  # Formatters, helpers
├── test/                           # Unit and widget tests
├── assets/                         # Images, fonts, Lottie SVGs
└── pubspec.yaml
```

## Feature-First Architecture

Dependencies flow inward: `presentation` depends on `domain` and `data`. `data` depends on network/storage.
Never import from another feature's `presentation` layer. Always use the router for navigation.

## Routing

All routing is handled via `go_router`. Do not use `Navigator.push`. Define routes in the central router configuration, typically located in `shared/router/` or within the root `app.dart`.

## Shared UI Components

UI components defined in `CLAUDE.md` must live in `lib/shared/widgets/` and be reused across features. Never re-create a SwaqCard or standard Scan Button inside a feature.
