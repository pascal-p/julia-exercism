"""
    luhn(str::AbstractString)

Determine whether `str` is valid per the Luhn checksum formula.
"""
function luhn(str::AbstractString)
    total = 0
    count = 0
    double = false

    for ch ∈ Iterators.reverse(str)
        isspace(ch) && continue
        '0' ≤ ch ≤ '9' || return false
        d = ch - '0'
        if double
            d *= 2
            d > 9 && (d -= 9)
        end
        total += d
        count += 1
        double = !double
    end

    count > 1 && total % 10 == 0
end
