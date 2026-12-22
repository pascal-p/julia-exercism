# Anagram

An anagram is a rearrangement of letters to form a new word.
Given a word and a list of candidates, select the sublist of anagrams of the given word.

Given `"listen"` and a list of candidates like `"enlists" "google"
"inlets" "banana"` the program should return a list containing
`"inlets"`.

## Source

Inspired by the Extreme Startup game [https://github.com/rchatley/extreme_startup](https://github.com/rchatley/extreme_startup)

## Lessons learned

- **Concrete `Vector{S}` return instead of `SubArray` view:** Replaced pre-allocated `ary::Vector{typeof(subject)} = fill("", length(candidates))` + `view(ary, 1:(ix-1))` with `result = S[]` and `push!(result, cand)`. This avoids unnecessary allocations when few candidates match, returns a concrete `Vector{S}` (matching caller expectations), and prevents conversion errors when `subject` and `candidates` have different `AbstractString` types.
- **Generic `AbstractString` dispatch:** Generalized `candidates::AbstractVector{String}` to `candidates::AbstractVector{S} where {S<:AbstractString}` so `SubString` vectors and heterogeneous `AbstractString[]` collections work without throwing `ArgumentError`.
- **Full-string Unicode `lowercase` & in-place sorting:** Applied `lowercase` to the full string before measuring `length` and sorting characters so multi-codepoint case expansions (e.g., `'İ'` → `"i\u0307"`) stay consistent. Replaced the `str_arychar` pre-fill loop + `sort` (two allocations) with the one-liner `char_key(s::AbstractString) = sort!(collect(s))` (one allocation).
- **Slice-free duplicate check & early guards:** Checked `cand ∉ result` directly instead of slicing `ary[1:(ix-1)]` on every match, and added `(isempty(subject) || isempty(candidates)) && return S[]` as a fast guard clause.
- **Accurate docstring:** Updated the docstring signature (4-space indented) and replaced the outdated `view(...)` doctest output with `Vector{String}`.

## Interactive Notebook

Launch the Pluto notebook from inside `anagram/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./anagram_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
