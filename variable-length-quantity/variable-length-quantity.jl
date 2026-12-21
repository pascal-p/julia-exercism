
const SHIFT = 7
const MOD::UInt8 = 0x80
const KEEP1::UInt8 = 0x7f

"""
    encode(vnum::AbstractVector{<:Integer}) -> Vector{UInt8}

Encode a sequence of integers in `0:typemax(UInt32)` into a Variable Length Quantity (VLQ)
byte vector. Throws `ArgumentError` for booleans, negative values, or values exceeding `UInt32`.

NOTE: encode is completely type-stable (`Vector{UInt8}` is inferred on all paths).
"""
function encode(vnum::AbstractVector{<:Integer})
    isempty(vnum) && return UInt8[]
    ## no longer necessary - loop can handle it nicely
    # length(vnum) == 1 && 0x0 ≤ first(vnum) ≤ 0x7f && return UInt8[first(vnum)]  # as AbstractVector is index-agnostic

    r_ary = UInt8[]
    for n ∈ vnum
        (0 ≤ n ≤ typemax(UInt32)) ||
            throw(ArgumentError("Expecting Unsigned Values in UInt32"))

        start = length(r_ary) + 1
        u = UInt32(n)
        push!(r_ary, u & KEEP1)             # push 7-bit chunks into r_ary little-endian
        u >>= SHIFT
        while u > 0x00
            push!(r_ary, (u & KEEP1) | MOD) # pushing each next 7-bit group with bit 7 set (| MOD)
            u >>= SHIFT
        end
        reverse!(@view r_ary[start:end])
    end

    r_ary
end

encode(::AbstractVector{Bool}) = throw(ArgumentError("Expecting Unsigned Values"))


"""
    decode(vnum::AbstractVector{UInt8}) -> Vector{UInt32}

Decode a Variable Length Quantity (VLQ) byte sequence into a `Vector{UInt32}` in a single
Horner-style pass. Throws `ArgumentError` on an incomplete trailing sequence (bit #7 of the
last byte is 1) and `OverflowError` if a decoded value exceeds `typemax(UInt32)`.

Result will be Vector{UInt32}, given the context (and constraints)

Ex. [0xff, 0xff, 0x7f] .& 0x7f ≡ [0x7f, 0x7f, 0x7f]
  next init. sum with lower byte 07f (at pos 3 above)    ≡ 0x0000007f
  next start at pos and shift 2 byte: UInt32(0x7f) << 7  ≡ 0x00003f80
  next pos 1                          UInt32(0x7f) << 14 ≡ 0x001fc000

  Σ(0x0000007f, 0x00003f80, 0x001fc000) ≡ 0x0001fffff
"""
function decode(vnum::AbstractVector{UInt8})
    rsum = Vector{UInt32}()
    isempty(vnum) && return rsum

    # vnum is non empty, is the bit #7 last byte (in vum) clear (i.e. 0)
    last(vnum) & MOD == MOD && throw(ArgumentError("bit #7 of last byte must be 0"))

    acc = zero(UInt32)
    for b ∈ vnum
        # when acc > typemax(UInt32) >> SHIFT, shifting left (<<) by 7 bits will overflow UInt32
        acc > (typemax(UInt32) >> SHIFT) &&
            throw(OverflowError("VLQ sequence exceeds UInt32"))

        acc = (acc << SHIFT) | (b & KEEP1)
        if iszero(b & MOD)
            push!(rsum, acc)
            acc = zero(UInt32)
        end
    end

    rsum
end
