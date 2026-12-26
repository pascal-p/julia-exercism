# Dominoes

## Instructions

Make a chain of dominoes.

Compute a way to order a given set of dominoes in such a way that they form a
correct domino chain (the dots on one half of a stone match the dots on the
neighboring half of an adjacent stone) and that dots on the halves of the
stones which don't have a neighbor (the first and last stone) match each other.

For example given the stones `[2|1]`, `[2|3]` and `[1|3]` you should compute something
like `[1|2] [2|3] [3|1]` or `[3|2] [2|1] [1|3]` or `[1|3] [3|2] [2|1]` etc, where the first and last numbers are the same.

For stones `[1|2]`, `[4|1]` and `[2|3]` the resulting chain is not valid: `[4|1] [1|2] [2|3]`'s first and last numbers are not the same. 4 != 3

Some test cases may use duplicate stones in a chain solution, assume that multiple Domino sets are being used.

## Lessons learned

- **Missed reversed orientations & backtracking bugs:** The original `find_next` only searched reversed stones `(d[2], d[1])` when no forward match `d[1] == curr[2]` existed, causing valid chains with reversed branches (such as `[(1, 2), (2, 3), (3, 1), (4, 2), (4, 2)]`) to fail. In addition, the outer loop mutated `cp_dominoes` without restoring removed stones across iterations, and the dead `length(candidates) == 0` branch indexed `dominoes[1]` while pushing `dominoes[end]`.
- **Linear-time Eulerian circuit (Hierholzer's algorithm):** Modeling dominoes as an undirected multigraph where each stone `(a, b)` is an edge (with self-loops contributing `+2` to degree) reduces chaining to finding an Eulerian circuit covering all edges. Checking `all(iseven ∘ length, values(adj))` and running iterative Hierholzer's algorithm verifies connectivity (`length(circuit) == n + 1`) and builds a valid chain in $O(V + E)$ time instead of exponential backtracking.
- **Empty typed vector bug, aliasing & `UInt8` overflow:** Returning `Dominoes[]` (`Vector{Vector{Tuple{UInt8,UInt8}}}`) crashed on `can_chain(Tuple{UInt8,UInt8}[])`, returning `dominoes` directly for singletons aliased the caller's input, and casting `length(dominoes)` to `TT = UInt8` threw `InexactError` for chains longer than 255 stones. Returning fresh `Tuple{T,T}[]` / `Tuple{T,T}[(T(a), T(b))]` and indexing edges in `Int` resolves all three.
- **Generic dispatch, `Bool` rejection & order-independent tests:** Replaced hardcoded non-`const` globals (`TT`, `Domino`, `Dominoes`) and `Vector{Tuple{UInt8,UInt8}}` dispatch with `const TT = UInt8` and generic `AbstractVector{Tuple{T1,T2}}` (plus an untyped `AbstractVector` fallback for `[]` / `Vector{Any}`), rejecting `Bool <: Integer` with `ArgumentError`. Updated `runtests.jl` from brittle hash-order-dependent exact arrays to a `is_valid_chain` validator, and added docstrings and `style-guide.md` conventions (`∈`, `ix`, implicit final returns, short-circuit guards).

## Source

### Created by

- @cmccandless

### Contributed to by

- @BethanyG
- @Dog
- @dvermd
- @N-Parsons
- @tqa236
- @yawpitch

### Adapted for Julia

- @corto
