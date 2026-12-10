const LIMIT = 3999

const ROMAN_NUMERALS::NTuple{13,Tuple{Int,String}} = (
    (1000, "M"),
    (900, "CM"),
    (500, "D"),
    (400, "CD"),
    (100, "C"),
    (90, "XC"),
    (50, "L"),
    (40, "XL"),
    (10, "X"),
    (9, "IX"),
    (5, "V"),
    (4, "IV"),
    (1, "I"),
)

to_roman(_::Bool) = throw(ArgumentError("Not implemented for boolean"))

"""
    to_roman(number::Integer)

Convert an integer in `1:3999` to its standard Roman numeral representation as
a `String`.

Throws `ErrorException` if `number` is outside `1:3999`, and `ArgumentError`
for `Bool` inputs.
"""
function to_roman(number::Integer)
    !(1 ≤ number ≤ LIMIT) &&
        throw(ErrorException("$(number) outside validity interval 1 ≤ number ≤ $(LIMIT)"))

    roman = IOBuffer()
    for (val, sym) ∈ ROMAN_NUMERALS
        q, number = divrem(number, val)
        for _ = 1:q
            write(roman, sym)
        end
        number == 0 && break
    end

    return String(take!(roman))
end
