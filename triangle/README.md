# Triangle

Determine if a triangle is equilateral, isosceles, or scalene.

An _equilateral_ triangle has all three sides the same length.

An _isosceles_ triangle has at least two sides the same length. (It is sometimes
specified as having exactly two sides the same length, but for the purposes of
this exercise we'll say at least two.)

A _scalene_ triangle has all sides of different lengths.

## Note

For a shape to be a triangle at all, all sides have to be of length > 0, and
the sum of the lengths of any two sides must be greater than or equal to the
length of the third side. See [Triangle Inequality](https://en.wikipedia.org/wiki/Triangle_inequality).

## Dig Deeper

The case where the sum of the lengths of two sides _equals_ that of the
third is known as a _degenerate_ triangle - it has zero area and looks like
a single line. Feel free to add your own code/tests to check for degenerate triangles.

## Source

The Ruby Koans triangle project, parts 1 & 2 [http://rubykoans.com](http://rubykoans.com)

## Lessons learned

- **Removing unnecessary metaprogramming:** Replaced the fragile `@check_args` macro (which inspected AST structure and threw single-arg `DomainError(msg)` on negative sides) with a plain helper `_unpack_sides` and `_is_valid_triangle`.
- **Consistent validity & zero-side bug:** Explicitly checking `a > 0 && b > 0 && c > 0` and `isfinite` fixed `is_isosceles([0, 0, 0])` and `is_isosceles([0, 2, 2])` returning `true`, rejected negative sides consistently as `false` instead of throwing, and ruled out `NaN` / `±Inf`.
- **Overflow-safe, zero-allocation triangle inequality:** Sorting the three unpacked scalars in registers with three compare-and-swaps (`0 < a ≤ b ≤ c`) avoids allocating a sorted copy, and checking `a ≥ c - b` avoids integer overflow on `a + b` for values near `typemax(Int)`.
- **Generic signatures & `Bool` guard:** Widened from `Vector{<:Number}` (which allowed `Complex` and rejected tuples/views) to `Union{AbstractVector{<:Real},Tuple{Vararg{Real}}}`, promoted mixed `Real` values via `promote(a, b, c)`, threw `ArgumentError` for `length(sides) ≠ 3`, and explicitly rejected `Bool` elements.
- **Idiomatic Julia & docstrings:** Added `"""..."""` docstrings with 4-space indented signatures above `is_equilateral`, `is_isosceles`, and `is_scalene`, using implicit final returns, short-circuit guards, and Unicode operators (`≤`, `≥`, `≠`).

## Interactive Notebook

Launch the Pluto notebook from inside `triangle/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./triangle_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
