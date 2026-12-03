"""
  Rational numbers: RationalNumber{T<:Integer} <: Real
    Rational number type, with numerator and denominator of type `T`.

  Caveat no Float management beyond power operation at this stage...
  Trying to avoid overflow...
"""

using InteractiveUtils

import Base: <, ≤, >, ≥, ==, ≠
import Base: +, -, *, /, //
import Base: promote_rule, typemin, typemax, show, write, read
import Base: numerator, denominator

const SIGNED_INT_LE64 = (Int8, Int16, Int32, Int64)
const STYPES = sort(subtypes(Signed), lt = (x, y) -> ≤(sizeof(x), sizeof(y)), rev = false)
const AF = AbstractFloat
const YaReal = Union{AF,AbstractIrrational,Integer} # Real == [ AbstractFloat, AbstractIrrational, Integer, Rational ]
#                                                   # obviously we want to exclude Rational
include("./ya-macros.jl")

#
struct RationalNumber{T<:Integer} <: Real
    num::T
    den::T

    function RationalNumber(num::T, den::T) where {T<:Integer}
        den == zero(typeof(den)) &&
            throw(ArgumentError("[1] Denominator cannot be 0 (num: $num, den: $den)"))
        den == num && return new{T}(Base.one(T), Base.one(T))

        ## get and change sign avoiding possible overflow
        sign = 1
        den, promoted_den, sign = promote_get_sign(den, sign)
        num, promoted_num, sign = promote_get_sign(num, sign)

        ## promote num if den was promoted and vice-versa
        num, promoted_num = promote_other(den, promoted_den, num, promoted_num)
        den, promoted_den = promote_other(num, promoted_num, den, promoted_den)

        ## simplify
        (num, den) = _div_by_gcd(num, den)

        ## re-apply sign
        num = sign < 0 ? num * sign : num

        if promoted_den  ## or promoted_num
            tn = typeof(den)
            new{tn}(tn(num), tn(den))
        else
            new{T}(num, den)
        end
    end
end

RationalNumber(r::RationalNumber) = r  ## Identity

RationalNumber(x::Integer) = RationalNumber(x, Base.one(typeof(x)))


for ix ∈ (1:(length(STYPES)-1))
    for jx ∈ (ix+1):length(STYPES)
        FT, TT = STYPES[ix], STYPES[jx]
        @eval begin
            RationalNumber(x::$FT, y::$TT) = RationalNumber($TT(x), y)
            RationalNumber(x::$TT, y::$FT) = RationalNumber(x, $TT(y))
        end
    end
end

RationalNumber{T}(x::Integer) where {T<:Integer} = RationalNumber(T(x), one(T))
RationalNumber{T}(r::RationalNumber) where {T<:Integer} = RationalNumber(T(r.num), T(r.den))

##
## Conversion & Promotion rules
##
Base.convert(::Type{F}, r::RationalNumber) where {F<:AbstractFloat} = F(r.num) / F(r.den)

promote_rule(::Type{RationalNumber{T}}, ::Type{S}) where {T<:Integer,S<:Integer} =
    RationalNumber{promote_type(T, S)}
promote_rule(
    ::Type{RationalNumber{T}},
    ::Type{RationalNumber{S}},
) where {T<:Integer,S<:Integer} = RationalNumber{promote_type(T, S)}
promote_rule(::Type{RationalNumber{T}}, ::Type{S}) where {T<:Integer,S<:AF} =
    promote_type(T, S)


##
## Relational
##
Base.zero(::Type{RationalNumber{T}}) where {T<:Integer} = RationalNumber(zero(T), one(T))
Base.one(::Type{RationalNumber{T}}) where {T<:Integer} = RationalNumber(one(T), one(T))

Base.isone(r::RationalNumber{T}) where {T<:Integer} = isone(r.num) && isone(r.den)
Base.iszero(r::RationalNumber{T}) where {T<:Integer} = iszero(r.num)

function Base.abs(r::RationalNumber{T}) where {T<:Integer}
    function _abs(x::Integer)::Integer
        num = abs(x)
        if signbit(num)
            if x ∈ SIGNED_INT_LE64
                num = abs(Int128(r.num))

            elseif isa(x, Int128)
                num = abs(BigInt(x))

            end  # No other cases
        end
        num
    end

    num, den = _abs(r.num), _abs(r.den)
    RationalNumber(num, den)
end

for op in (:<, :≤, :>, :≥, :≠)
    @eval begin
        ## rational only
        # ($op)(r₁::RationalNumber, r₂::RationalNumber)::Bool =
        #    ($op)(r₁.num * r₂.den, r₂.num * r₁.den)
        ($op)(r₁::RationalNumber, r₂::RationalNumber)::Bool =
            ($op)(mul_checked(r₁.num, r₂.den), mul_checked(r₂.num, r₁.den))

        ## mix right
        ($op)(r::RationalNumber, x::Integer)::Bool = ($op)(r, RationalNumber(x))
        ($op)(r::RationalNumber, x::YaReal)::Bool = ($op)(r.num / r.den, x)

        ## mix left
        ($op)(x::Integer, r::RationalNumber)::Bool = ($op)(RationalNumber(x), r)
        ($op)(x::YaReal, r::RationalNumber)::Bool = ($op)(x, r.num / r.den)
    end
end

==(r₁::RationalNumber, r₂::RationalNumber) = r₁.num == r₂.num && r₁.den == r₂.den
==(r::RationalNumber, x::Integer) = ==(r, RationalNumber(x))
==(x::Integer, r::RationalNumber) = ==(RationalNumber(x), r)



##
## Arithmetic
##
"""mul_checked for signed integers ONLY"""
mul_checked(x::Integer, y::Integer)::Integer = op_checked(*, x, y)

"""add_checked for signed integers ONLY"""
add_checked(x::Integer, y::Integer)::Integer = op_checked(+, x, y)

"""sub_checked for signed integers ONLY"""
function sub_checked(x::Integer, y::Integer)
    r = x - y

    if typeof(x) ∈ SIGNED_INT_LE64 && typeof(y) ∈ SIGNED_INT_LE64 && r == Int128(x) - y # y will be promoted
        r  # no overflow for Int64

    elseif typeof(x) ∈ STYPES && typeof(y) ∈ STYPES && r == BigInt(x) - y
        r  # no overflow for Int128

    elseif x == 0 || y == 0
        r

    elseif x < 0 && y > 0 && r > 0  # r should be <0!
        r = _retry(-, r, x, y)

    elseif x > 0 && y < 0 && r < 0  # r should be >0!
        r = _retry(-, r, x, y)

    elseif x < 0 && y < 0 && r > 0
        r = _retry(-, r, x, y)

    elseif x > 0 && y > 0 && r < 0
        r = _retry(-, r, x, y)

        #else
        #  throw(ArgumentError("Not yet implemented for op - "))
    end
    r
end

function op_checked(op, x::Integer, y::Integer)
    """
    • If both x, y are ≤ Int64: compute r_wide = op(Int128(x), Int128(y)).
      • If r == r_wide → no overflow → return r (stays Int64).
      • Else → overflow happened → return r_wide (exact Int128)!
    • Else if both are Signed and neither is BigInt (i.e. at least one is Int128): compute r_wider = op(BigInt(x), BigInt(y)).
      • If r == r_wider → no overflow → return r (stays Int128).
      • Else → overflow happened → return r_wider (exact BigInt)!
    • Else (BigInt): r is already exact → return r.
    """
    r = op(x, y)

    if typeof(x) ∈ SIGNED_INT_LE64 && typeof(y) ∈ SIGNED_INT_LE64
        r_wide = op(Int128(x), Int128(y))
        return r == r_wide ? r : r_wide

    elseif x isa Signed && y isa Signed && !(x isa BigInt || y isa BigInt)
        r_wider = op(BigInt(x), BigInt(y))
        return r == r_wider ? r : r_wider
    end
    r
end

function _retry(op, r::Integer, x::Integer, y::Integer)::Integer
    if r == 0 && x ≠ 0 && y ≠ 0
        typeof(r) == Int64 && (r = op(Int128(x), Int128(y)))
        # is r still 0? x ≠ 0 && y ≠ 0 still...
        r == 0 && typeof(r) == Int128 && (r = op(BigInt(x), BigInt(y)))

    elseif r < x || r < y
        typeof(r) == Int64 && (r = op(Int128(x), Int128(y)))                       # Redo with Int128

        (r < x || r < y) && typeof(r) == Int128 && (r = op(BigInt(x), BigInt(y)))  # Redo with BigInt
    else
        # NOOP looks ok
    end
    r
end

## Avoid overflow whenever possible...
for (op, opchk) in ((:+, add_checked), (:-, sub_checked))
    @eval begin
        ($op)(r₁::RationalNumber, r₂::RationalNumber) = RationalNumber(
            ($opchk)(mul_checked(r₁.num, r₂.den), mul_checked(r₁.den, r₂.num)),
            mul_checked(r₁.den, r₂.den),
        )

        ($op)(r::RationalNumber, x::Integer) = ($op)(r, RationalNumber(Integer(x)))

        ($op)(x::Integer, r::RationalNumber) = ($op)(RationalNumber(Integer(x)), r)
    end
end

for op in (:*,)
    @eval begin
        ($op)(r₁::RationalNumber, r₂::RationalNumber) =
            RationalNumber(mul_checked(r₁.num, r₂.num), mul_checked(r₁.den, r₂.den))

        ($op)(r::RationalNumber, x::Integer) = ($op)(r, RationalNumber(Integer(x)))

        ($op)(x::Integer, r::RationalNumber) = ($op)(RationalNumber(Integer(x)), r)
    end
end

function Base.:/(r₁::RationalNumber{T}, r₂::RationalNumber{T}) where {T<:Integer}
    r₂.num == 0 && throw(ArgumentError("[2] Denominator cannot be 0"))
    # RationalNumber(r₁.num * r₂.den, r₁.den * r₂.num)
    RationalNumber(mul_checked(r₁.num, r₂.den), mul_checked(r₁.den, r₂.num))
end

## Power :^
@check_undefined_form function Base.:^(
    r::RationalNumber{T},
    x::Integer,
)::RationalNumber where {T<:Integer}
    iszero(x) && return one(typeof(r))
    if x < 0
        iszero(r.num) && throw(
            ArgumentError(
                "(num: $(r.num), den: $(r.den)) undefined for negative power $(x)",
            ),
        )
        m = x isa Base.BitSigned ? unsigned(-x) : -x  # NOTE: in 2's complement, unsigned(-typemin(Int8)) === UInt8(128) with zero overflow and zero widening!)
        RationalNumber(r.den ^ m, r.num ^ m)
    else
        RationalNumber(r.num ^ x, r.den ^ x)
    end
end

@check_undefined_form function Base.:^(
    r::RationalNumber{T},
    x::YaReal,
)::YaReal where {T<:Integer}
    iszero(x) && return one(YaReal)
    r.num^x / r.den^x
end

@check_undefined_form function Base.:^(
    x::YaReal,
    r::RationalNumber{T},
)::YaReal where {T<:Integer}
    iszero(r) && return one(typeof(x))
    isone(r) && return YaReal(x)
    x ^ (r.num / r.den)
end

#
# Special case - handling ℯ
#
function Base.:^(::Irrational{:ℯ}, r::RationalNumber{T}) where {T<:Integer}
    iszero(r) && return one(typeof(ℯ))
    isone(r) && return ℯ
    ℯ ^ (r.num / r.den)
end

"""
    //(num, den)

Divide two integers or rational numbers, giving a [`Rational`](@ref) result.

# Examples
```jldoctest
julia> 3 // 5
3//5

julia> (3 // 5) // (2 // 1)
3//10
```
"""
//(n::Integer, d::Integer) = RationalNumber(n, d)

//(r::RationalNumber, x::Integer) = r / RationalNumber(x)

//(x::Integer, r::RationalNumber) = RationalNumber(x) / r

//(r₁::RationalNumber, r₂::RationalNumber) = r₁ / r₂


## unary
+(x::RationalNumber) = RationalNumber(+x.num, x.den)
-(x::RationalNumber) = RationalNumber(-x.num, x.den)


##
## Others
##
numerator(x::Integer) = x
numerator(r::RationalNumber{T}) where {T<:Integer} = r.num

denominator(x::Integer) = one(x)
denominator(r::RationalNumber{T}) where {T<:Integer} = r.den

typemin(::Type{RationalNumber{T}}) where {T<:Signed} = RationalNumber(typemin(T), one(T))
typemin(::Type{RationalNumber{T}}) where {T<:Integer} = RationalNumber(zero(T), one(T))     ## Actually Unsigned
typemax(::Type{RationalNumber{T}}) where {T<:Integer} = RationalNumber(typemax(T), one(T))

Base.show(io::IO, r::RationalNumber{T}) where {T<:Integer} = print(io, "$(r.num)//$(r.den)")

function read(s::IO, ::Type{RationalNumber{T}}) where {T<:Integer}
    r = read(s, T)
    i = read(s, T)
    r//i
end

write(s::IO, r::RationalNumber) = write(s, numerator(r), denominator(r))

##
## Utils
##

function _div_by_gcd(n::Integer, d::Integer)::Tuple{Integer,Integer}
    n, d = abs(n), abs(d)
    x = _gcd(n, d)
    abs(x) == 1 ? (n, d) : (div(n, x), div(d, x))
end

function _gcd(n::Integer, d::Integer)::Integer
    """
    Calculate gcd(n, d)
    """
    n, d = n < d ? (d, n) : (n, d)
    iszero(d) && return n

    r = n
    while r > 1
        r = n % d
        n, d = d, r
    end

    return r == 0 ? n : r
end


function promote_get_sign(n::Integer, sign)
    function _promote(n::Integer)
        if isa(n, BigInt)
            n
        elseif n == typemin(typeof(n))
            promote_f_t(n)
        else
            n
        end
    end

    promoted = false
    if n < 0
        sign *= -1
        n = _promote(n) * -1 # n = promote_f_t(n) * -1
        @assert n > 0
        promoted = true
    end

    n, promoted, sign
end

function promote_other(this, promoted, other, promoted_other)
    if promoted && !promoted_other
        other = typeof(this)(other)
        promoted_other = true
    end

    other, promoted_other
end

## No advantage in defining a macro
# macro promote_f_t(n)
#   quote
#     local stypes = sort(subtypes(Signed), lt=(x, y) -> ≤(sizeof(x), sizeof(y)), rev=false)

#     for (type_f, type_t) in zip(stypes[1:end-1], stypes[2:end])
#       isa($(esc(n)), type_f) && return type_t($(esc(n)))
#     end
#   end
# end

function promote_f_t(n::Signed)::Signed
    for (type_f, type_t) in zip(STYPES[1:(end-1)], STYPES[2:end])
        isa(n, type_f) && return type_t(n)
    end
    n
end
