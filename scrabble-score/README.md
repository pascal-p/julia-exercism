# Scrabble Score

Given a word, compute the Scrabble score for that word.

## Letter Values

You'll need these:

```text
Letter                           Value
A, E, I, O, U, L, N, R, S, T       1
D, G                               2
B, C, M, P                         3
F, H, V, W, Y                      4
K                                  5
J, X                               8
Q, Z                               10
```

## Examples

"cabbage" should be scored as worth 14 points:

- 3 points for C
- 1 point for A, twice
- 3 points for B, twice
- 2 points for G
- 1 point for E

And to total:

- `3 + 2*1 + 2*3 + 2 + 1`
- = `3 + 2 + 6 + 3`
- = `5 + 9`
- = 14

## Extensions

- You can play a double or a triple letter.
- You can play a double or a triple word.

## Source

Inspired by the Extreme Startup game [https://github.com/rchatley/extreme_startup](https://github.com/rchatley/extreme_startup)

## Lessons learned

- **Zero-allocation O(1) lookup table:** Replaced `Dict{Char,Int}` + regex `split`/`filter`/`join` + array comprehension with a 26-element `NTuple{26,Int}` (`LETTER_SCORES`) indexed by `letter_index(c)`. Using `nothing` as the default for optional `double_letter`/`triple_letter` kwargs avoids allocating empty `Vector{Char}`s on every call (`@allocated score("OxyphenButazone") == 0`).
- **ASCII-only range checks vs. Unicode case-folding:** Checking `'A' ≤ c ≤ 'Z'` and `'a' ≤ c ≤ 'z'` directly avoids mis-scoring Unicode characters such as long-s `'ſ'` (where `uppercase('ſ') == 'S'`), `'é'`, and `'İ'`, which now cleanly score `0`.
- **Generic signatures & concrete return type:** Generalized `String` / `Vector{Char}` to `AbstractString` / `AbstractVector{Char}` (supporting `SubString` and `@view`), and dropped the abstract `::Integer` return annotation so `score` always returns a concrete `Int`.
- **Bitmask tracking for bonus letters:** Replaced `Dict{Char,Bool}` and `uppercase.(vopt)` allocations in bonus scoring with `UInt32` bitmasks (`bonus_mask`, `seen_mask`), and fixed the `length(vopt) > 2` validation gap so passing more than 2 bonus letters now consistently throws `AssertionError`.
- **Docstring placement:** Moved docstrings *above* `function` definitions with 4-space indented signatures (strings inside a function body are discarded, not registered as docstrings in Julia).
- **Preserved custom contract:** Kept the repository's existing `double_letter` / `triple_letter` extensions and `ArgumentError` tests for whitespace-containing or ASCII-letterless strings (`"#!@@!"`, `"la petite souris, ..."`).

## Interactive Notebook

Launch the Pluto notebook from inside `scrabble-score/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./scrabble-score_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
