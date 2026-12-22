# Pascal's Triangle

Compute Pascal's triangle up to a given number of rows.

In Pascal's Triangle each number is computed by adding the numbers to
the right and left of the current position in the previous row.

```text
    1
   1 1
  1 2 1
 1 3 3 1
1 4 6 4 1
# ... etc
```

## Source

Pascal's Triangle at Wolfram Math World [http://mathworld.wolfram.com/PascalsTriangle.html](http://mathworld.wolfram.com/PascalsTriangle.html)

## Lessons learned

- **Concrete container types & type stability:** Replaced `[]` (`Vector{Any}`) and `zeros(Integer, ix)` / `ones(Integer, ix)` (`Vector{Vector{Integer}}`, which heap-boxes every element) with `PT = promote_type(T, Int)` and `Vector{Vector{PT}}` across all return paths (including `iszero(n) && return Vector{PT}[]`).
- **Avoiding redundant allocations & `collect(1:n)`:** Allocated the outer `Vector{Vector{PT}}(undef, n)` once and built each row with `Vector{PT}(undef, ix)` + `row[1] = row[end] = one(PT)`, removing `collect(1:n)`, unnecessary `ones(...)` pre-fills, and the `n ≤ 2` special case.
- **Overflow protection & `BigInt` support:** Used `Base.checked_add` for interior entries so `Int64` overflow (starting at row 68, where `binomial(67, 33) > typemax(Int64)`) throws `OverflowError` instead of silently wrapping, while `triangle(BigInt(n))` returns concrete `Vector{Vector{BigInt}}` without overflow.
- **Idiomatic error handling & `Bool` guard:** Fixed `DomainError(n, "must be ≥ 0")` so the offending value `n` is stored in `err.val`, and added `triangle(::Bool)` dispatch to reject `Bool <: Integer` with `ArgumentError`.

## Interactive Notebook

Launch the Pluto notebook from inside `pascals-triangle/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./pascals-triangle_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
