"""
    lpp(n::Integer)

Return the largest palindrome made from the product of two `n`-digit integers
(`n ≥ 1`), or `nothing` if none exists. Rejects non-positive and `Bool` inputs.
"""
function lpp(n::Integer)
    (n isa Bool || n ≤ 0) &&
        throw(ArgumentError("lpp is expecting a strictly positive integer value"))
    res = _dispatch_lpp(n, nothing)
    res === nothing ? nothing : res[1]
end

lpp(::Any) = throw(ArgumentError("lpp is expecting a strictly positive integer value"))

"""
    lpp₂(n::Integer; f::Real = 0.09)

Return `(palindrome, p, q)` for the largest palindrome made from two `n`-digit
integers in `[⌈(10^n - 1)(1 - f)⌉, 10^n - 1]` with `0 < f ≤ 1`, or `nothing`
if none exists in that window.
"""
function lpp₂(n::Integer; f::Real = 0.09)
    (n isa Bool || n ≤ 0) &&
        throw(ArgumentError("lpp₂ is expecting a strictly positive integer value"))
    (0 < f ≤ 1) || throw(ArgumentError("f must satisfy 0 < f ≤ 1, got $f"))
    _dispatch_lpp(n, f)
end

lpp₂(::Any; f::Real = 0.09) =
    throw(ArgumentError("lpp₂ is expecting a strictly positive integer value"))

function _dispatch_lpp(n::Integer, f::Union{Real,Nothing})
    if n ≤ 9
        _largest_palindrome_product(Int64, Int(n), f)
    elseif n ≤ 18
        _largest_palindrome_product(Int128, Int(n), f)
    else
        _largest_palindrome_product(BigInt, Int(n), f)
    end
end

function _reverse_digits(x::T)::T where {T<:Integer}
    rev = zero(T)
    while x > zero(T)
        x, d = divrem(x, T(10))
        rev = rev * T(10) + d
    end
    rev
end

function _largest_palindrome_product(
    ::Type{T},
    n::Int,
    f::Union{Real,Nothing},
) where {T<:Integer}
    n == 1 && return (T(9), T(9), T(1))

    lo = T(10)^(n - 1)
    scale = lo * T(10)
    hi = scale - one(T)
    lim = f === nothing ? lo : max(lo, ceil(T, hi * (1 - f)))
    min_half = (lim * lim) ÷ scale

    # Every 2n-digit palindrome is divisible by 11, so at least one factor is a
    # multiple of 11. Iterate candidate 2n-digit palindromes from largest down.
    eleven = T(11)
    d_hi = hi - (hi % eleven)
    for half ∈ hi:-1:max(lo, min_half)
        pal = half * scale + _reverse_digits(half)
        d_lo = max(lim, cld(pal, hi))
        for d ∈ d_hi:(-eleven):d_lo
            if pal % d == zero(T)
                q = pal ÷ d
                if lim ≤ q ≤ hi
                    return (pal, max(d, q), min(d, q))
                end
            end
        end
    end

    nothing
end

"""
    ispalindrome(n::Integer) -> Bool

Check whether integer `n` is a base-10 palindrome using zero-allocation
half-digit reversal. Negative integers always return `false`.
"""
@inline function ispalindrome(n::Integer)::Bool
    (n < 0 || (n % 10 == 0 && n ≠ 0)) && return false
    rev = zero(n)
    while n > rev
        n, d = divrem(n, 10)
        rev = rev * 10 + d
    end
    n == rev || n == rev ÷ 10
end
