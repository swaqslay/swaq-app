# UI & Styling Rules — Swaq Flutter App

Load this file when implementing new UI components or layouts.

## 1. The Single Source of Truth

**`CLAUDE.md` is the ultimate authority on all things design.** You must rigidly follow the color palettes, typography specs, and glassmorphic card instructions listed within it.

## 2. No Material Defaults

- Never use default Flutter components like AppBar, BottomNavigationBar, or Card without significant customization to match the "Dark Luxury" aesthetic.
- The default app background should be pure black (`SwaqColors.bgPrimary`) or near-black (`SwaqColors.bgSecondary`).

## 3. Glassmorphic Style

- Swaq Cards use a linear gradient background (`SwaqColors.bgCard` with opacity) and a frosted border (`SwaqColors.glassBorder`).
- Do NOT use solid drop shadows (`BoxShadow` with high opacity/elevation). The emphasis is on glowing accents and glass depth.

## 4. Typography

- Use `DM Sans` for almost all text, prioritizing huge sizes for main statistics ("hero numbers").
- Sections labels must be uppercase, highly tracked, and muted (`textTertiary`).

## 5. Animations

- Leverage `flutter_animate` to easily apply staggered fade-ins, slide-ins, and scales to lists and text sequentially.
- Shimmer effects should be used as loading skeletons via the `shimmer` package instead of default CircularProgressIndicators.
- Avoid abrupt state transitions; things should subtly fade or animate into place.
