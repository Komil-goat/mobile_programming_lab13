## Part 2 · Implicit and tween

### T4 — Curves.easeOutBack
`Curves.easeOutBack` adds an overshoot and settle at the end of the animation: instead of stopping monotonically at the target (`t = 1.0`), the curve rises slightly past `1.0` near the end of the duration and then pulls back to `1.0`. Applied to `AnimatedAlign`, the sliding dot moves slightly past its target alignment (`0.75` or `-0.75`) and rebounds cleanly into place, giving the motion a spring-like pop.

### T5 — Why `ValueKey(_count)` is required
`AnimatedSwitcher` only triggers its `transitionBuilder` when the `child` is a *different* widget (different `runtimeType` or `key`). Without `ValueKey(_count)`, Flutter treats the new `Text('$_count')` as the same `Text` widget and updates its string in place, so no fade or scale transition plays.

### Part 2 Questions
1. **Tapping the FAB twice quickly while the box is growing:** It turns around smoothly from its current in-flight size/colour without jumping or restarting from `100`. That shows an implicit animation remembers its current rendered value and starts the new animation from there.
2. **`begin: 0.5` in `TweenAnimationBuilder`:** `begin` is used only on the very first build (so it starts at `0.5` on first appearance, or animates from `0.5` to `_target` initially if different). On every subsequent rebuild/tap, `begin` is ignored and the animation runs from the current value to the new `end`.
3. **Which curve in T6 makes the logo go past its end point and come back:** `Curves.elasticOut` overshoots the end point and oscillates back. It is still a tween between two values (`0` and `1`): the curve simply outputs values greater than `1.0` (and below `0.0`), and `Tween.lerp` extrapolates past `end`.
