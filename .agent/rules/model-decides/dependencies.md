# Dependencies Rules — Swaq Flutter App

Load this file when adding or updating packages.

## 1. Before Adding a Package

Verify: active maintenance, reasonable adoption, Dart 3 / cross-platform support, acceptable license, no critical vulnerabilities.

## 2. Check Existing Dependencies First

No duplicate packages. The project already uses:
- `flutter_riverpod` for State Management
- `go_router` for Routing
- `dio` for Networking
- `shared_preferences` & `flutter_secure_storage` for persistence
- `fl_chart` for graphs
- `lucide_icons` for iconography
- `image_picker` for photo selection
- `lottie` & `flutter_animate` & `shimmer` for animations
- `cached_network_image` & `flutter_svg` for UI assets

**Do not add replacements for these tools.** (e.g. Do not add `http` or `provider` or `get_it`).

## 3. No Micro-Dependencies

If a function can be done in ~30 lines of Dart code without complex native bindings, write it. Don't add a specialized package for simple math, basic date formatting (use `intl` which is already included), or minor UI tweaks.

## 4. Updates

Use `flutter pub outdated` to check for major updates. Run `flutter pub get` after changing `pubspec.yaml` to ensure lockfile sync.
