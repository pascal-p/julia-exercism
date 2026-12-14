
"""
    isisogram(str::AbstractString) -> Bool

Return `true` if `str` is an isogram (a word or phrase with no repeating letters,
ignoring letter case and all non-letter characters). Supports full Unicode strings.

# Examples
```jldoctest
julia> isisogram("subdermatoglyphic")
true

julia> isisogram("Alphabet")
false
```
"""
isisogram(s::AbstractString) =
    s |> Base.Fix1(Iterators.filter, isletter) |> Base.Fix1(allunique, lowercase)
# NOTE: Julia's Base.Fix1 curries the first argument of any 2-arg function with zero overhead:

# or:
# isisogram(str::AbstractString) = allunique(lowercase, Iterators.filter(isletter, str))
# isisogram(str::AbstractString) = allunique(lowercase(ch) for ch ∈ str if isletter(ch))
