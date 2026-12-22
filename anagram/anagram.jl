"""
    detect_anagrams(subject::AbstractString, candidates::AbstractVector{S}) where {S<:AbstractString} -> Vector{S}

Return the unique elements of `candidates` that are case-insensitive anagrams
of `subject`, excluding words identical to `subject` (ignoring case).

Full-string `lowercase` is applied before measuring length and sorting
characters so Unicode case expansions (such as `'İ'` → `"i\\u0307"`) are
handled accurately.

# Examples
```julia
julia> detect_anagrams("listen", ["enlists", "google", "inlets", "banana"])
1-element Vector{String}:
 "inlets"
```
"""
function detect_anagrams(
    subject::AbstractString,
    candidates::AbstractVector{S},
) where {S<:AbstractString}
    (isempty(subject) || isempty(candidates)) && return S[]

    subject_lw = lowercase(subject)
    subject_len = length(subject_lw)
    subject_key = char_key(subject_lw)
    result = S[]

    for cand ∈ candidates
        cand_lw = lowercase(cand)
        (cand_lw == subject_lw || length(cand_lw) ≠ subject_len) && continue

        if char_key(cand_lw) == subject_key && cand ∉ result
            push!(result, cand)
        end
    end

    result
end

detect_anagrams(::Any, ::Any) =
    throw(ArgumentError("Expecting a string and a vector of strings"))

char_key(s::AbstractString) = sort!(collect(s))
