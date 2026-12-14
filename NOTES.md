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
