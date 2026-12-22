"""
    ispangram(input)

Return `true` if `input` contains every alphabetic character (case insensitive).
"""

const LEN_ALPHA = 26

function ispangram(input::AbstractString)::Bool
    seen = Set{Char}()
    for ch in input
        if 'a' ≤ ch ≤ 'z'
            push!(seen, ch)
        elseif 'A' ≤ ch ≤ 'Z'
            push!(seen, Char(ch + 32))
        end
        length(seen) == LEN_ALPHA && return true
    end
    return false
end
