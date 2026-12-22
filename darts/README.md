# Darts

Write a function that returns the earned points in a single toss of a Darts game.

[Darts](https://en.wikipedia.org/wiki/Darts) is a game where players
throw darts to a [target](https://en.wikipedia.org/wiki/Darts#/media/File:Darts_in_a_dartboard.jpg).

In our particular instance of the game, the target rewards with 4 different amounts of points, depending on where the dart lands:

* If the dart lands outside the target, player earns no points (0 points).
* If the dart lands in the outer circle of the target, player earns 1 point.
* If the dart lands in the middle circle of the target, player earns 5 points.
* If the dart lands in the inner circle of the target, player earns 10 points.

The outer circle has a radius of 10 units (This is equivalent to the total radius for the entire target), the middle circle a radius of 5 units, and the inner circle a radius of 1. Of course, they are all centered to the same point (That is, the circles are [concentric](http://mathworld.wolfram.com/ConcentricCircles.html)) defined by the coordinates (0, 0).

Write a function that given a point in the target (defined by its `real` cartesian coordinates `x` and `y`), returns the correct amount earned by a dart landing in that point.

## Source

Inspired by an exercise created by a professor Della Paolera in Argentina

## Lessons learned

- **Overflow-safe distance with `hypot(x, y)`:** Replaced `√(x^2 + y^2)` with `hypot(x, y)` to avoid silent integer overflow (e.g. `typemax(Int64)^2 == 1` producing a false bullseye) and floating-point intermediate overflow/underflow (e.g. `(1e200)^2 == Inf`).
- **`NaN` handling via `≤` guards:** Flipped the `>` chain to `dist ≤ 1 && return 10`, `dist ≤ 5 && return 5`, `dist ≤ 10 && return 1`, falling through to `0`. Because every comparison against `NaN` is `false`, `NaN` inputs now return `0` instead of falling into the `else 10` bullseye branch.
- **Exact coordinate dispatch (`Real` vs `Number`) & `Bool` guard:** Narrowed `score` from `::Number` to `::Real` so `Complex` inputs are rejected with `DomainError((x, y), ...)` (storing the offending value in `err.val`), and added `Bool` guards rejecting `Bool <: Real` with `ArgumentError` (including `(::Bool, ::Bool)` to avoid method ambiguity).
- **Idiomatic Julia & zero allocations:** Used short-circuit `≤` guards with an implicit final return `0`, dropped the redundant `distance` wrapper, documented `score` with a 4-space indented docstring, and verified type stability (`Int`) and zero allocations across mixed `Real` types (`Int`, `Float64`, `Rational`, `BigInt`).

## Interactive Notebook

Launch the Pluto notebook from inside `darts/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./darts_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
