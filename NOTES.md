## Part 1 · Setup

### Part 1 Questions
1. **First question in the Flutter animations decision tree (`docs.flutter.dev/ui/animations`):** *"Is your animation more like a drawing, or is it code-based?"* (for code-based animations, the tree then asks whether it repeats forever, uses discontinuous values, or coordinates multiple widgets to choose between implicit and explicit).
2. **Three rows in T2 that are really uses of a controller (explicit) even though you may never create one yourself:** `2 · Physics`, `8 · Shared element` (`Hero`), and `9 · Staggered` (and internally `3 · Pre-canned` and `10 · Animated list` also manage controllers under the hood).
3. **Built-in animation that also slowed down with `timeDilation = 5.0`:** The `MaterialPageRoute` page push/pop transition (as well as the `ListTile` ink splash ripple).

## Part 2 · Implicit and tween

### T4 — Curves.easeOutBack
`Curves.easeOutBack` adds an overshoot and settle at the end of the animation: instead of stopping monotonically at the target (`t = 1.0`), the curve rises slightly past `1.0` near the end of the duration and then pulls back to `1.0`. Applied to `AnimatedAlign`, the sliding dot moves slightly past its target alignment (`0.75` or `-0.75`) and rebounds cleanly into place, giving the motion a spring-like pop.

### T5 — Why `ValueKey(_count)` is required
`AnimatedSwitcher` only triggers its `transitionBuilder` when the `child` is a *different* widget (different `runtimeType` or `key`). Without `ValueKey(_count)`, Flutter treats the new `Text('$_count')` as the same `Text` widget and updates its string in place, so no fade or scale transition plays.

### Part 2 Questions
1. **Tapping the FAB twice quickly while the box is growing:** It turns around smoothly from its current in-flight size/colour without jumping or restarting from `100`. That shows an implicit animation remembers its current rendered value and starts the new animation from there.
2. **`begin: 0.5` in `TweenAnimationBuilder`:** `begin` is used only on the very first build (so it starts at `0.5` on first appearance, or animates from `0.5` to `_target` initially if different). On every subsequent rebuild/tap, `begin` is ignored and the animation runs from the current value to the new `end`.
3. **Which curve in T6 makes the logo go past its end point and come back:** `Curves.elasticOut` overshoots the end point and oscillates back. It is still a tween between two values (`0` and `1`): the curve simply outputs values greater than `1.0` (and below `0.0`), and `Tween.lerp` extrapolates past `end`.

## Part 3 · Explicit, staggered and physics

### Part 3 Questions
1. **Commenting out `_controller.dispose()` after pressing Repeat:** Going back to the home list throws a `FlutterError: _ExplicitDemoState was disposed with an active Ticker.` pointing to the `AnimationController(vsync: this, ...)` creation line in `lib/demos/explicit_demo.dart`.
2. **`damping: 12` vs `damping: 30`:** With `damping: 12` (underdamped), the card overshoots the center and oscillates before settling. With `damping: 30` (overdamped), it creeps back slowly with zero overshoot. Critical damping is $2 \times \sqrt{180 \times 1} \approx 26.83$, which gives the fastest return without any overshoot.
3. **Overlapping parts in the staggered animation:** `_width` (`Interval(0.25, 0.6)`) overlaps with `_radius` (`Interval(0.5, 0.8)`), and `_radius` overlaps with `_color` (`Interval(0.75, 1.0)`). To make every part run strictly sequentially, use `0.0–0.25`, `0.25–0.5`, `0.5–0.75`, and `0.75–1.0`.
4. **`AnimatedBuilder` vs `setState` inside `addListener`:** `AnimatedBuilder` rebuilds only its `builder` subtree (and reuses its `child`) on each frame, whereas `setState` marks the entire `State` dirty and reruns the whole `build` method—including `Scaffold`, `AppBar`, and buttons—on every tick.

## Part 4 · Hero, Material motion and animated lists

### T14 — AnimatedList vs AnimatedGrid
Switching the shopping list to a 2-column `AnimatedGrid` required replacing `GlobalKey<AnimatedListState>` with `GlobalKey<AnimatedGridState>`, passing a `SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 2.0)` as `gridDelegate`, and swapping `SizeTransition` for `ScaleTransition` + `FadeTransition` when animating removed grid tiles out (since grid cells have fixed aspect ratio rather than collapsing vertically).

### Part 4 Questions
1. **Two Heroes on the same screen with the same tag:** Flutter throws a `FlutterError` (`There are multiple heroes that share the same tag within a subtree.`) at the moment a route push or pop tries to start the Hero flight.
2. **Why `removeItem` needs a builder for the removed item:** The element has already been removed from `_items` before the exit animation finishes, so Flutter cannot ask `itemBuilder` for `_items[index]` anymore; the `removeItem` callback supplies a one-off widget snapshot to animate out.
3. **`FadeThroughTransition` vs `SharedAxisTransition`:** `SharedAxisTransition` tells the user that two screens sit next to each other in space or sequence (used for the 3-step onboarding flow). `FadeThroughTransition` is for unrelated top-level destinations (used between `Inbox`, `Starred`, and `Onboarding` in the bottom `NavigationBar`).

## Part 5 · Custom, Lottie and Rive

### Asset Sources and Licences
- **`assets/lottie/heart.json`**: `TwitterHeartButton.json` from `xvrh/lottie-flutter` (`https://github.com/xvrh/lottie-flutter/blob/master/example/assets/TwitterHeartButton.json`, originally from `airbnb/lottie-ios`). **Licence:** Apache-2.0 / MIT.
- **`assets/rive/vehicles.riv`**: `vehicles.riv` from `rive-app/rive-flutter` (`https://github.com/rive-app/rive-flutter/blob/master/example/assets/vehicles.riv` / `https://cdn.rive.app/animations/vehicles.riv`). **Licence:** MIT License (Copyright (c) 2020 Rive).

### Part 5 Questions
1. **Removing `super(repaint: progress)` from `WavePainter`:** The wave stops moving because nothing notifies `RenderCustomPaint` to repaint on each animation tick. Changing `shouldRepaint` to return `true` does not fix it because `shouldRepaint` only runs when the widget tree rebuilds with a new `WavePainter` instance, and `_CustomDemoState.build` never reruns on controller ticks.
2. **Lottie JSON timing (`assets/lottie/heart.json`):** `fr = 60`, `ip = 0`, `op = 116`. Computed duration is $(op - ip) / fr = 116 / 60 \approx 1.933\text{ s}$ (1933 ms), matching `composition.duration`.
3. **One thing a Rive state machine can do that a Lottie file cannot:** Blend and transition interactively between multiple animation states at runtime in response to live inputs (`SMITrigger`, `SMIBool`, `SMINumber`) and pointer events, rather than only playing/scrubbing a single fixed timeline.
4. **When `CustomPainter` is a better choice than a Lottie file:** When you need minimal bundle size (no JSON asset), dynamic theme colours from `Theme.of(context)`, or geometry computed directly from live data (charts, progress rings, audio waveforms).

## Checkpoint Questions

1. **Trace one frame of `ExplicitDemo` from screen refresh to rotated logo:**
   - The platform vsync signal invokes the `Ticker` (created by `SingleTickerProviderStateMixin` on `_ExplicitDemoState` in `lib/demos/explicit_demo.dart` via Flutter's `ticker_provider.dart`).
   - On each tick, the `Ticker` calls `_controller` (`AnimationController` in `lib/demos/explicit_demo.dart`), which advances its `value` between `0.0` and `1.0`.
   - `_turns` (`CurvedAnimation` in `lib/demos/explicit_demo.dart`) reads `_controller.value` and transforms it with `Curves.easeInOut`.
   - `RotationTransition` (in `lib/demos/explicit_demo.dart`, an `AnimatedWidget` listening to `_turns`) rebuilds its inner `Transform` widget with the new angle (`_turns.value * 2 * pi`).
   - `Transform` updates its underlying render object (`RenderTransform` in Flutter's `rendering/proxy_box.dart`), which paints the `FlutterLogo` at the rotated transform matrix.
2. **Implicit vs explicit:**
   - *Implicit:* `ImplicitDemo` (`AnimatedContainer`, `AnimatedOpacity`, `AnimatedAlign`) — ideal because toggling `_big` only needs smooth transitions between two target states without manual playback control.
   - *Explicit:* `ExplicitDemo` / `StaggeredDemo` — needed for forward/reverse/repeat/stop controls, slider scrubbing, and coordinated `Interval` choreography. Switch from implicit to explicit whenever you need looping, scrubbing, physics simulations, or multi-stage sequences.
3. **What `Tween` and `Curve` decide:**
   - `Tween` decides the output value range and type (`begin` to `end` via `lerp`). `Curve` decides how fast normalized time `t` progresses across `[0, 1]`.
   - For `Tween<double>(begin: 100, end: 200)` at half the duration (`t = 0.5`): `Curves.linear` gives `150.0`. `Curves.easeIn` starts slowly (`Curves.easeIn.transform(0.5) < 0.5`), so its value is **smaller** (about `131.6`).
4. **What `Hero` and `AnimatedList` require:**
   - `Hero` needs an identical `tag` on both the source and destination routes; if missing or mismatched, no flight happens (and duplicate tags on one route throw a `FlutterError`).
   - `AnimatedList` needs a `GlobalKey<AnimatedListState>` and matching `insertItem`/`removeItem` calls whenever the backing list changes; if out of sync, the list displays wrong items or throws a `RangeError`.
5. **Why every `AnimationController` must be disposed, and why `vsync` is required:**
   - `dispose()` stops and releases the `Ticker`; omitting it throws `disposed with an active Ticker` in debug and leaks CPU/memory in release.
   - `vsync` attaches the `Ticker` to a `TickerProvider` so it ticks in sync with the display refresh and automatically mutes when the widget is offscreen, preventing wasted work and battery drain.
