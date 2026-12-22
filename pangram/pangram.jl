const ALL_ASCII_LETTERS = (UInt32(1) << 26) - UInt32(1)

"""
    ispangram(input)

Return `true` if `input` contains every ASCII letter (`'a'`–`'z'`, case insensitive).

Uses a zero-allocation `UInt32` bitmask and returns early as soon as all 26
letters have been seen. Non-ASCII Unicode characters (e.g. `'é'`, `'ß'`, `'İ'`)
are ignored.
"""
function ispangram(input::AbstractString)::Bool
    mask = UInt32(0)
    for ch ∈ input
        if 'a' ≤ ch ≤ 'z'
            mask |= UInt32(1) << (ch - 'a')
        elseif 'A' ≤ ch ≤ 'Z'
            mask |= UInt32(1) << (ch - 'A')
        else
            continue
        end
        mask == ALL_ASCII_LETTERS && return true
    end
    false
end
