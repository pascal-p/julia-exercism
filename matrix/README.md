# Matrix

Given a string representing a matrix of numbers, return the rows and columns of
that matrix.

So given a string with embedded newlines like:

```text
9 8 7
5 3 2
6 6 7
```

representing this matrix:

```text
    1  2  3
  |---------
1 | 9  8  7
2 | 5  3  2
3 | 6  6  7
```

your code should be able to spit out:

- A list of the rows, reading each row left-to-right while moving
  top-to-bottom across the rows,
- A list of the columns, reading each column top-to-bottom while moving
  from left-to-right.

The rows for our example matrix:

- 9, 8, 7
- 5, 3, 2
- 6, 6, 7

And its columns:

- 9, 5, 6
- 8, 3, 6
- 7, 2, 7


## Running the tests

To run the tests, run `julia runtests.jl`

## Source

Warmup to the `saddle-points` warmup. [http://jumpstartlab.com](http://jumpstartlab.com)

## Lessons learned

- **Concrete storage & type stability:** Replaced `const VM{T} = Union{Vector{T},Matrix{T}}` (which caused `VM{T}(undef, shape...)` to throw a `MethodError` when `seed == 0`) and `_shape::Tuple{Vararg{Int}}` with `YaMatrix{T<:Number,N}` storing `_content::Matrix{T}` and `_shape::NTuple{N,Int}`. This keeps `shape`, `row`, and `column` fully type-stable and handles 1D `(n,)` shapes as `n × 1` matrices.
- **Robust parsing & whitespace handling:** Switched `YaMatrix{T}(input::AbstractString)` from `split(input, r"\n")` / `split(row, r"\s+")` to `eachsplit(input, '\n'; keepempty = false)` with `strip` and `eachsplit(line)` so `SubString` inputs, leading/trailing/multiple spaces, tabs, `\r\n`, and blank lines all parse cleanly without allocating regexes or intermediate token arrays for every row.
- **Explicit error contracts:** Replaced `@assert` checks with standard Julia exceptions (`ArgumentError` for invalid shapes or empty/whitespace-only input, `DimensionMismatch` for ragged rows instead of leaving `#undef` entries or crashing, and `BoundsError` for out-of-range `row`/`column` indices). Also fixed the one-number column test in `runtests.jl` that was mistakenly calling `row(matrix, 1)` instead of `column(matrix, 1)`.
- **Idiomatic Julia & docstrings:** Adopted `∈`, `≤`/`≥`, `ix`/`jx` loop indices, short-circuit guards (`cond || throw(...)`), `parse.(T, eachsplit(...))`, `@views`, implicit final returns, generic `Integer` index parameters on `row`/`column`, and triple-quoted docstrings above `YaMatrix`, `shape`, `row`, and `column`.
