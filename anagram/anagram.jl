"""
Given a candidate (subject) and a list of candidates return the
  (sub)list of candidates that are anagram of subject

julia> detect_anagrams("listen", ["enlists", "google", "inlets", "banana"])
1-element view(::Vector{String}, 1:1) with eltype String:
 "inlets"
"""
function detect_anagrams(
    subject::AbstractString,
    candidates::AbstractVector{S},
) where {S<:AbstractString}
    subject_lw = lowercase(subject)
    subject_len = length(subject_lw)
    subject_char_sorted = str_arychar(subject_lw)
    result = S[]

    for cand ∈ candidates
        cand_lw = lowercase(cand)
        cand_lw == subject_lw && continue ## Ignore identical words (case-insensitive)
        length(cand_lw) ≠ subject_len && continue ## Ignore ≠ length

        if str_arychar(cand_lw) == subject_char_sorted && cand ∉ result
            push!(result, cand)
        end
    end

    result
end

detect_anagrams(::Any, ::Any) =
    throw(ArgumentError("Expecting a string and a vector of strings"))

@inline function str_arychar(input::AbstractString)
    ch_ary = fill(' ', length(input)) # pre-allocate
    for (ix, ch) ∈ enumerate(input)   # fill
        ch_ary[ix] = ch
    end
    ch_ary |> sort
end
