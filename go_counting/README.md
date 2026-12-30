# Go Counting

Welcome to Go Counting.

## Instructions

Count the scored points on a Go board.

In the game of go (also known as baduk, igo, cờ vây and wéiqí) points
are gained by completely encircling empty intersections with your
stones. The encircled intersections of a player are known as its
territory.

Write a function that determines the territory of each player. You may
assume that any stones that have been stranded in enemy territory have
already been taken off the board.

Write a function that determines the territory which includes a specified coordinate.

Multiple empty intersections may be encircled at once and for encircling
only horizontal and vertical neighbors count. In the following diagram
the stones which matter are marked "O" and the stones that don't are
marked "I" (ignored).  Empty spaces represent empty intersections.

```text
+----+
|IOOI|
|O  O|
|O OI|
|IOI |
+----+
```

To be more precise an empty intersection is part of a player's territory
if all of its neighbors are either stones of that player or empty
intersections that are part of that player's territory.

For more information see
[wikipedia](https://en.wikipedia.org/wiki/Go_%28game%29) or [Sensei's
Library](http://senseis.xmp.net/).

## Source

### Created by

- @yunchih

### Contributed to by

- @cmccandless
- @Dog
- @dvermd
- @N-Parsons
- @tqa236
- @yawpitch

### Adapted for julia

- @corto

## Lessons learned

- **Contested territory color tracking:** The original `get_territory` duplicated `elseif color == WHITE && xy_color == BLACK` (omitting `BLACK` → `WHITE`) and reused `NONE == ' '` for both "no stone seen yet" and "contested", allowing a later stone to overwrite a contested region's owner. Tracking `has_black` and `has_white` booleans during flood-fill determines ownership cleanly and unambiguously.
- **Starting flood-fill from the seed cell:** Passing only `neighbors` to `get_territory` dropped single empty intersections bordered by both `BLACK` and `WHITE` (e.g., `(3, 2)`, `(2, 3)`, and `(4, 3)` on the 5×5 board, which also hid a wrong expectation in `runtests.jl`). Seeding the stack/visited set with `Point(x, y)` handles all empty regions uniformly.
- **Visited check and O(V + E) traversal:** Replaced the typo `p ∉ done` (instead of `ρ ∉ done`) and O(N²) slice-rebuilding `[neighbors[2:end]..., c_neighbors...]` with an iterative DFS using `Set{Point}` and `pop!`/`push!` on `Vector{Point}`.
- **Bounds checking before `UInt8` conversion & board validation:** Validating `1 ≤ x ≤ x_lim` and `1 ≤ y ≤ y_lim` before converting `Integer` arguments to `TT` (`UInt8`) prevents `InexactError` on out-of-range coordinates like `300`. `GoBoard` now validates non-empty rectangular shape, `typemax(TT)` bounds, and valid cell characters with `ArgumentError`, and accepts `AbstractVector{<:AbstractString}`.
- **Concrete types, `const` globals, and idiomatic Julia:** Marked `TT` as `const`, removed non-`const` `Union{Point,Nothing}` aliases in favor of concrete `Set{Point}` and `Vector{Point}`, computed in-bounds neighbors directly without `UInt8` underflow/overflow, adopted `∈`/`∉`/`≤`/`≠`, implicit final returns, short-circuit guards, and accurate 4-space indented docstrings.
