const LETTER_SCORES = (
    1,  # A
    3,  # B
    3,  # C
    2,  # D
    1,  # E
    4,  # F
    2,  # G
    4,  # H
    1,  # I
    8,  # J
    5,  # K
    1,  # L
    3,  # M
    1,  # N
    1,  # O
    3,  # P
    10, # Q
    1,  # R
    1,  # S
    1,  # T
    1,  # U
    4,  # V
    4,  # W
    8,  # X
    4,  # Y
    10, # Z
)

"""
    letter_index(c::Char)

Return the 1-based alphabet index (`1:26`) for an ASCII English letter `'A':'Z'` or
`'a':'z'`, or `0` for any other character.

Checking ASCII code ranges directly avoids Unicode case-folding quirks such as
`uppercase('ſ') == 'S'`.
"""
function letter_index(c::Char)
    'A' ≤ c ≤ 'Z' && return Int(c - 'A') + 1
    'a' ≤ c ≤ 'z' && return Int(c - 'a') + 1
    0
end

"""
    score(word::AbstractString; double_letter = nothing, triple_letter = nothing)

Compute the Scrabble score for `word`, returning a concrete `Int`.

Returns `0` for an empty string. Throws `ArgumentError` if `word` contains whitespace or
contains no ASCII English letters. Non-ASCII letters, digits, and punctuation inside an
otherwise valid word score `0`.

Optional bonus arguments accept at most two ASCII letters for **either** `double_letter`
or `triple_letter` (not both). Each requested bonus letter must appear in `word`, and if
it occurs multiple times it is multiplied only once.
"""
function score(
    word::AbstractString;
    double_letter::Union{Nothing,AbstractVector{Char}} = nothing,
    triple_letter::Union{Nothing,AbstractVector{Char}} = nothing,
)
    isempty(word) && return 0

    any(isspace, word) && throw(ArgumentError("Not a valid word!"))

    has_ascii_letter = false
    for c ∈ word
        if letter_index(c) > 0
            has_ascii_letter = true
            break
        end
    end
    has_ascii_letter || throw(ArgumentError("Not a valid word!"))

    has_double = double_letter !== nothing && !isempty(double_letter)
    has_triple = triple_letter !== nothing && !isempty(triple_letter)
    @assert !(has_double && has_triple) "Cannot specify both double_letter and triple_letter"

    if has_double
        @assert length(double_letter) ≤ 2 "At most 2 bonus letters allowed"
        return _score_with_bonus(word, double_letter, 2)
    elseif has_triple
        @assert length(triple_letter) ≤ 2 "At most 2 bonus letters allowed"
        return _score_with_bonus(word, triple_letter, 3)
    end

    total = 0
    for c ∈ word
        ix = letter_index(c)
        if ix > 0
            @inbounds total += LETTER_SCORES[ix]
        end
    end
    total
end

"""
    _score_with_bonus(word::AbstractString, bonus_letters::AbstractVector{Char}, factor::Int)

Score `word` applying `factor` (`2` or `3`) to the first occurrence of each letter in
`bonus_letters`. Uses `UInt32` bitmasks so no heap allocations are needed.
"""
function _score_with_bonus(
    word::AbstractString,
    bonus_letters::AbstractVector{Char},
    factor::Int,
)
    bonus_mask = UInt32(0)
    for letter ∈ bonus_letters
        ix = letter_index(letter)
        @assert ix > 0 "Bonus letter $(letter) must be an ASCII English letter"
        bonus_mask |= UInt32(1) << (ix - 1)
    end

    seen_mask = UInt32(0)
    total = 0
    for c ∈ word
        ix = letter_index(c)
        ix == 0 && continue
        bit = UInt32(1) << (ix - 1)
        @inbounds val = LETTER_SCORES[ix]
        if (bonus_mask & bit) ≠ 0 && (seen_mask & bit) == 0
            seen_mask |= bit
            total += factor * val
        else
            total += val
        end
    end

    for letter ∈ bonus_letters
        ix = letter_index(letter)
        bit = UInt32(1) << (ix - 1)
        @assert (seen_mask & bit) ≠ 0 "Expecting letter $(letter) to be in word: $(word)"
    end

    total
end
