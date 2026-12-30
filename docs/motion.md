# Tudio Motion Language (`lib/design_system/motion/`)

Complete, paint-only motion primitives designed to wrap existing widgets without modifying visual layouts, static rects, assets, or design-system component internals. Every wrapper honors `MediaQuery.disableAnimationsOf(context)` and renders final states immediately with zero running controllers.

## Tokens (`AppMotion`)
- **Durations:** `instant` (`90ms`), `fast` (`160ms`), `base` (`280ms`), `slow` (`480ms`), `hero` (`700ms`), `textRollDuration` (`220ms`), `shineDuration` (`700ms`), `shakeDuration` (`300ms`).
- **Curves:** `standard` (`easeOutCubic`), `emphasized` (`Cubic(0.22, 1, 0.36, 1)`), `exit` (`easeInCubic`).
- **Springs:** `springSnappy` (`m:1 k:520 c:34`), `springSoft` (`m:1 k:260 c:26`), `springBouncyLite` (`m:1 k:380 c:22`).
- **Stagger:** `45ms` per item, capped at `400ms`, first `8` items.

## Primitives
- **`AppSpringBuilder`** — Physics `SpringSimulation` builder; retargets mid-flight preserving velocity.
- **`AppSlidingPill`** — Shared pill gliding between `N` equal slots with ~10% mid-flight stretch-and-settle.
- **`AppTextRoll`** — Vertical text roll (`220ms`); `Semantics` exposes only the final string.
- **`AppShine`** — One-time diagonal highlight sweep (`700ms`) clipped to rounded shape.
- **`AppPop` / `AppShake`** — Confirmation scale pulse (`1.0→1.08→1.0`) and damped shake (`6px`, `300ms`).
- **`AppLiquidFill`** — Smoothly flowing segmented progress fill driven by `springSoft`.
- **`AppSharedElement`** — Hero-based flight hook with reduced-motion fallback.
- Plus existing `AppPressable`, `AppReveal`, `AppCountUp`, `AppProgressFill`, `AppTabIndicatorMotion`, `AppPageTransitions`, and `AppDockMotion`.
