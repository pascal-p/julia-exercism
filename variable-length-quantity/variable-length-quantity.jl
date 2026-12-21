"""
The goal of this exercise is to implement VLQ encoding/decoding.

In short, the goal of this encoding is to encode integer values in a way that would save bytes.
Only the first 7 bits of each byte is significant (right-justified; sort of like an ASCII byte).
So, if you have a 32-bit value, you have to unpack it into a series of 7-bit bytes.
Of course, you will have a variable number of bytes depending upon your integer.
To indicate which is the last byte of the series, you leave bit #7 clear. In all of the preceding bytes, you set bit #7.

So, if an integer is between 0-127, it can be represented as one byte.
Although VLQ can deal with numbers of arbitrary sizes, for this exercise we will restrict ourselves to only numbers that fit in a 32-bit unsigned integer.
Here are examples of integers as 32-bit values, and the variable length quantities that they translate to:

 NUMBER        VARIABLE QUANTITY
00000000              00
00000040              40
0000007F              7F
00000080             81 00
00002000             C0 00
00003FFF             FF 7F
00004000           81 80 00
00100000           C0 80 00
001FFFFF           FF FF 7F
00200000          81 80 80 00
08000000          C0 80 80 00
0FFFFFFF          FF FF FF 7F

"""

const SHIFT = 7
const MOD = 0x80
const KEEP1 = 0x7f

"""
NOTE: encode is completely type-stable (Vector{UInt8} which is inferred on all paths
"""
function encode(vnum::AbstractVector{<:Integer})
    isempty(vnum) && return UInt8[]
    ## no longer necessary - lopp can handle it nicely
    # length(vnum) == 1 && 0x0 ≤ first(vnum) ≤ 0x7f && return UInt8[first(vnum)]  # as AbstractVector is index-agnostic

    r_ary = UInt8[]
    for n ∈ vnum
        (0 ≤ n ≤ typemax(UInt32)) ||
            throw(ArgumentError("Expecting Unsigned Values in UInt32"))

        start = length(r_ary) + 1
        u = UInt32(n)
        push!(r_ary, UInt8(u & KEEP1))             # push 7-bit chunks into r_ary little-endian
        u >>= SHIFT
        while u > 0x00
            push!(r_ary, UInt8((u & KEEP1) | MOD)) # pushing each next 7-bit group with bit 7 set (| MOD)
            u >>= SHIFT
        end
        reverse!(@view r_ary[start:end])
    end

    r_ary
end

encode(::AbstractVector{Bool}) = throw(ArgumentError("Expecting Unsigned Values"))


"""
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

    rsum = Vector{UInt32}()
    acc = zero(UInt32)
    for b ∈ vnum
        # acc > typemax(UInt32) >> SHIFT, shifting left by 7 bits will overflow UInt32 → throw(OverflowError("VLQ sequence exceeds UInt32"))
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
