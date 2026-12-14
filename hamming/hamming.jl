"""
    distance(s₁::AbstractString, s₂::AbstractString)

Calculate the Hamming distance between two equal-length DNA strands `s₁` and `s₂`.
Throws `ArgumentError` if the strands do not have the same character length.

# Example
```jldoctest
julia> distance("GAGCCTACTAACGGGAT", "CATCGTAATGACGGCCT")
7
```
"""
function distance(s₁::AbstractString, s₂::AbstractString)
    length(s₁) ≠ length(s₂) && throw(ArgumentError("strand must have the same length"))
    s₁ == s₂ && return 0  # encompasses # s₁ == "" && s₂ == "" && return 0

    # zero allocations:
    mapreduce(≠, +, s₁, s₂; init = 0) # ≡ count(c₁ ≠ c₂ for (c₁, c₂) ∈ zip(s₁, s₂))
end
