# Word Search

In word search puzzles you get a square of letters and have to find specific words in them.

For example:

```text
jefblpepre
camdcimgtc
oivokprjsm
pbwasqroua
rixilelhrs
wolcqlirpc
screeaumgr
alxhpburyi
jalaycalmp
clojurermt
```

There are several programming languages hidden in the above square.

Words can be hidden in all kinds of directions: left-to-right, right-to-left, vertical and diagonal.

Given a puzzle and a list of words return the location of the first and last letter of each word.

## Running the tests

To run the tests, run `julia runtests.jl`

## Source

This is a classic toy problem, but we were reminded of it by seeing it in the Go Tour.

## Lessons learned

- **Diagonal bounds bug on non-square grids:** In `_dir_dia_up` (direction 5, top-right to bottom-left), the row bound was checked against `ws.dim.ncols` instead of `ws.dim.nrows`, missing valid matches on tall grids and throwing `BoundsError` on wide grids. Replacing the four directional helpers and custom `@for_` macro with a single `(dr, dc)` direction-vector loop and an upfront endpoint bounds check (`1 ≤ end_r ≤ nrows && 1 ≤ end_c ≤ ncols`) eliminates the entire class of copy-paste boundary bugs.
- **Single-character, empty, and Unicode inputs:** Indexing strings by character position failed with `BoundsError` on 1-character and empty words and `StringIndexError` on multi-byte UTF-8 characters. Storing the grid as a concrete `Matrix{Char}` and collecting search words into `Vector{Char}` gives O(1) character indexing, full Unicode support, and clean validation of empty or ragged grids in the `WordSearch` constructor.
- **Concrete types & idiomatic Julia:** Replaced the abstract field `grid::AbstractVector{AbstractString}` and untyped `matches = []` with `grid::Matrix{Char}` and a tuple constant `DIRECTIONS`, dropped intermediate per-word `Dict` allocations, and adopted `∈` loops, Unicode `≤`/`≠`, short-circuit guards, implicit final returns, and 4-space indented docstrings.
