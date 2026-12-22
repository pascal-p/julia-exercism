"""
    trinary_to_decimal(str::AbstractString) -> Int

Convert a trinary (base-3) string containing only `'0'`, `'1'`, and `'2'` to its
decimal `Int` equivalent in a single zero-allocating pass using Horner's method.

Returns `0` for empty strings or strings containing any invalid character (including
whitespace, signs, or non-ASCII characters). Throws `OverflowError` if the result
exceeds `typemax(Int)`.
"""
function trinary_to_decimal(str::AbstractString)
    acc = 0
    for ch ∈ str
        '0' ≤ ch ≤ '2' || return 0
        acc = Base.checked_add(Base.checked_mul(acc, 3), ch - '0')
    end
    acc
end

"""
    trinary_to_decimal(ch::Char) -> Int

Convert a single trinary digit character (`'0'`, `'1'`, or `'2'`) to its `Int`
value, returning `0` for any other character.
"""
trinary_to_decimal(ch::Char) = '0' ≤ ch ≤ '2' ? Int(ch - '0') : 0
