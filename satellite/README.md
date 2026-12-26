# Satellite

Imagine you need to transmit a binary tree to a satellite approaching Alpha
Centauri and you have limited bandwidth. Since the tree has no repeating
items it can be uniquely represented by its [pre-order and in-order traversals][wiki].

Write the software for the satellite to rebuild the tree from the traversals.

A pre-order traversal reads the value of the current node before (hence "pre")
reading the left subtree in pre-order. Afterwards the right subtree is read
in pre-order.

An in-order traversal reads the left subtree in-order then the current node and
finally the right subtree in-order. So in order from left to right.

For example the pre-order traversal of this tree is [a, i, x, f, r].
The in-order traversal of this tree is [i, a, f, x, r]

```
  a
 / \
i   x
   / \
  f   r
```

Note: the first item in the pre-order traversal is always the root.

[wiki]: https://en.wikipedia.org/wiki/Tree_traversal


## Running the tests

To run the tests, run `runtests.jl`

Alternatively, you can tell Python to run the pytest module:
`python -m pytest satellite_test.py`

## Lessons learned

- **Duplicate detection logic (`&&` vs. `||`):** Checking `has_duplicate(pre_o) && has_duplicate(in_o)` missed cases where only one traversal contained repeated items (relying accidentally on a downstream missing-root error). Validating `allunique(pre_o)` upfront and rejecting duplicate keys while building the `in_o` index dictionary ensures single-side duplicates fail immediately with a clear `ArgumentError`.
- **`Base` equality & `Node` constructors:** Default `==` on immutable structs compares fields by `===`, which breaks structural equality for mutable payloads (e.g., `Vector{Int}`) and mixed numeric types. Extending `Base.:(==)` (preserving Julia's three-valued `missing` semantics), `Base.isequal`, `Base.hash`, and `Base.convert`, plus adding a promoting outer `Node(v; l, r)` constructor, makes `Node` behave idiomatically across all value types.
- **Generic `AbstractVector` dispatch & `missing`/`nothing` values:** Relaxing `Vector{T}` (shared `{T}`) to `AbstractVector` with `promote_type(eltype(pre_o), eltype(in_o))` accepts views, ranges, and mixed element types without `MethodError`. Using `isnothing(rix)` and `isequal`-based lookup avoids `TypeError` on `missing` values and handles `nothing` payloads cleanly.
- **$O(n)$ reconstruction with zero slice allocations:** Replacing repeated `findfirst` scans and recursive array slicing (`pre_o[2:rix]`, `in_o[1:rix-1]`, etc. — $O(n^2)$ time and allocations on skewed trees) with a single pre-sized `Dict{eltype(in_o),Int}` index map (keyed by `eltype(in_o)` so mismatched signed/unsigned inputs never trigger `InexactError` during index construction) and integer index bounds `(pre_lo, pre_hi, in_lo, in_hi)` reduces reconstruction to $O(n)$ time and eliminates intermediate subarray allocations while validating subtree membership in $O(1)$ via `in_lo ≤ rix ≤ in_hi`.
- **Style & docstrings:** Adopted `style-guide.md` conventions (`∈` in loops, `ix` loop index, `≤`, short-form one-liners, implicit final returns, short-circuit guards), removed commented-out debug `println`, and added docstrings with 4-space indented signatures above `Node` and `tree_from_traversals`.

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
