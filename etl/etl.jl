"""
    transform(input::AbstractDict{K}) where {K}

Invert a legacy Scrabble score mapping from `score => letters` into a concrete
`Dict{Char,V}` mapping each lowercased letter to its score.

Preserves the score key type `K` when `isconcretetype(K)` (e.g. `Int32`), and
falls back to `Int` for abstract key types such as `Any` or `Integer` (including
empty untyped `Dict()`).
"""
function transform(input::AbstractDict{K}) where {K}
    V = isconcretetype(K) ? K : Int
    output = Dict{Char,V}()
    sizehint!(output, sum(length, values(input); init = 0))
    for (score, letters) ∈ input, letter ∈ letters
        output[lowercase(letter)] = score
    end
    output
end
