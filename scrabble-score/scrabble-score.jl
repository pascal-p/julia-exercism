const Letter_Value = Dict{Char,Int}(
    'A' => 1,
    'E' => 1,
    'I' => 1,
    'O' => 1,
    'U' => 1,
    'L' => 1,
    'N' => 1,
    'R' => 1,
    'S' => 1,
    'T' => 1,
    'D' => 2,
    'G' => 2,
    'B' => 3,
    'C' => 3,
    'M' => 3,
    'P' => 3,
    'F' => 4,
    'H' => 4,
    'V' => 4,
    'W' => 4,
    'Y' => 4,
    'K' => 5,
    'J' => 8,
    'X' => 8,
    'Q' => 10,
    'Z' => 10,
)

function score(
    word::AbstractString;
    double_letter::AbstractVector{Char} = Char[],
    triple_letter::AbstractVector{Char} = Char[],
)
    isempty(word) && return 0

    any(isspace, word) && throw(ArgumentError("Not a valid word!"))

    # Eliminate non English ASCII alpha char (avoids Unicode case-folding like 'ſ' -> 'S').
    word_ascii = filter(c -> ('A' ≤ c ≤ 'Z') || ('a' ≤ c ≤ 'z'), word)

    isempty(word_ascii) && throw(ArgumentError("Not a valid word!"))

    ## Add the following constraints (do not care if it is possible or not in game)
    double_norm = check_and_normalize(double_letter, length(triple_letter))
    triple_norm = check_and_normalize(triple_letter, length(double_letter))

    extra, vopt, fact = false, Char[], 1
    for (opt, k) ∈ ((double_norm, 2), (triple_norm, 3))
        if !isempty(opt) && check_validity(opt, word_ascii)
            extra, vopt, fact = true, opt, k
        end
    end

    extra ? score_with_bonus(word_ascii, vopt, fact) :
    sum(Letter_Value[uppercase(l)] for l ∈ word_ascii)
end

function score_with_bonus(word::AbstractString, vopt::AbstractVector{Char}, fact::Integer)
    """
    if letter to double/triple appears several times in word, make sure it is
    doubled/tripled only once
    """
    tot_score, used_letters = 0, Dict{Char,Bool}()

    for l ∈ word
        lu = uppercase(l)
        l_score = Letter_Value[lu]

        letter_pts = if lu ∈ vopt && !get(used_letters, lu, false)
            used_letters[lu] = true
            fact * l_score
        else
            l_score
        end

        tot_score += letter_pts
    end

    tot_score
end

function check_and_normalize(vopt::AbstractVector{Char}, len::Integer)
    """
    double letters (no more than 2/per word) xor
    triple letters (no more than 2/per word) not both
    """
    if !isempty(vopt)
        @assert length(vopt) ≤ 2 "At most 2 bonus letters allowed"
        @assert len == 0 "Cannot specify both double_letter and triple_letter"
        ## normalize double/triple => uppercase
        return uppercase.(vopt)
    end

    Char[]
end

function check_validity(vopt::AbstractVector{Char}, word::AbstractString)
    """
    Check given letters from vopt are used in word
    """
    word_upper = uppercase(word)
    for letter ∈ vopt
        @assert occursin(uppercase(letter), word_upper) "Expecting letter $(letter) to be in word: $(word)"
    end

    true
end
