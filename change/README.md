# Change

Correctly determine the fewest number of coins to be given to a customer such
that the sum of the coins' value would equal the correct amount of change.

## For example

- An input of 15 with [1, 5, 10, 25, 100] should return one nickel (5)
  and one dime (10) or [5, 10]
- An input of 40 with [1, 5, 10, 25, 100] should return one nickel (5)
  and one dime (10) and one quarter (25) or [5, 10, 25]

## Edge cases

- Does your algorithm work for any given set of coins?
- Can you ask for negative change?
- Can you ask for a change value smaller than the smallest coin value?

## Running the tests

To run the tests, run `julia ./runtests.julia`

## Submitting Exercises

Note that, when trying to submit an exercise, make sure the solution is in the `$EXERCISM_WORKSPACE/julia/change` directory.

You can find your Exercism workspace by running `exercism debug` and looking for the line that starts with `Workspace`.

For more detailed information about running tests, code style and linting,
please see [Running the Tests](http://exercism.io/tracks/julia/tests).

## Source

Software Craftsmanship - Coin Change Kata [https://web.archive.org/web/20130115115225/http://craftsmanship.sv.cmu.edu:80/exercises/coin-change-kata](https://web.archive.org/web/20130115115225/http://craftsmanship.sv.cmu.edu:80/exercises/coin-change-kata)

## Lessons learned

- **Input validation & unsorted/non-positive coins:** The original `solve` relied on `coins` being sorted and positive: unsorted inputs produced unsorted change lists, negative coins triggered `BoundsError` via `t - c > target + 1`, and zero-valued coins were never rejected. Validating `target ≥ 0`, `all(>(0), coins)`, and rejecting `Bool <: Integer` before early-returning on `target == 0`—then sorting and deduplicating coins `≤ target` without mutating the input—handles all invalid and unsorted inputs cleanly.
- **Generic integer dispatch & small-integer overflow:** Replaced hardcoded `const T = Int` / `AbstractVector{Int}` with generic `AbstractVector{<:Integer}` and `Integer` arguments, computing the concrete result element type via `promote_type` while indexing the DP table in `Int` so small integer targets like `Int8(127)` or large coins like `typemax(UInt64)` never overflow.
- **Concrete empty returns & low-allocation DP:** Replaced `return []` (`Vector{Any}`) + abstract `::AbstractVector{Int}` return conversion with `R[]`, and replaced the per-cell `Vector` copying (`[c, ch...]`), per-iteration `filter(...)` allocations, and trailing-zero sentinel slicing (`[1:end-1]`) with two flat arrays (`min_coins` + `last_coin`) and exact-length backtracking. Iterating sorted coins with strict `<` guarantees non-decreasing output without re-sorting.
- **Idiomatic Julia, cleanup & docstrings:** Removed unused alternate helpers (`find_fewest_coins₂`, `alloc_array₂`) and unrelated commented-out scratch output from another exercise, moved the Python-style in-body docstring above `function find_fewest_coins` with a 4-space indented signature, and applied `style-guide.md` conventions (`∈`, `ix`, `≤`, `≠`, implicit final returns, short-circuit guards).

## Submitting Incomplete Solutions

It's possible to submit an incomplete solution so you can see how others have completed the exercise.
