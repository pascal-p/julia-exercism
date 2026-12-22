const MAX_U128_DIGITS = 38
# 38 * UInt128(9)^38 = 69342413799322778839643975158550188998 ≤ typemax(UInt128)
# 39 * BigInt(9)^39  = 640504927462165667703027244227660956271 > typemax(UInt128)

"""
    isarmstrong(n::Integer) -> Bool

Return `true` if `n` is an Armstrong (narcissistic) number—a non-negative
integer equal to the sum of its base-10 digits each raised to the power of the
number of digits—and `false` otherwise.

Uses `UInt128` arithmetic via `ndigits`/`divrem` for up to 38 digits (zero heap
allocations for fixed-width integers) and `BigInt` with early exit beyond that.
Negative integers return `false`; `Bool` throws `ArgumentError`.

# Examples
```jldoctest
julia> isarmstrong(0)
true

julia> isarmstrong(9)
true

julia> isarmstrong(10)
false

julia> isarmstrong(153)
true

julia> isarmstrong(-153)
false
```

Source: https://en.wikipedia.org/wiki/Narcissistic_number
"""
function isarmstrong(n::Integer)
    n < 0 && return false
    d = ndigits(n)
    d ≤ MAX_U128_DIGITS ? _isarmstrong_sum(n, d, UInt128) : _isarmstrong_sum(n, d, BigInt)
end

isarmstrong(::Bool) = throw(ArgumentError("Bool is not a valid integer input"))

function _isarmstrong_sum(n::Integer, d::Int, ::Type{T}) where {T<:Integer}
    acc = zero(T)
    rem = n
    while rem > 0
        rem, digit = divrem(rem, 10)
        acc += T(digit)^d
        acc > n && return false
    end
    acc == n
end
