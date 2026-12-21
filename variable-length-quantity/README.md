# Variable Length Quantity

Implement variable length quantity encoding and decoding.

The goal of this exercise is to implement [VLQ](https://en.wikipedia.org/wiki/Variable-length_quantity) encoding/decoding.

In short, the goal of this encoding is to encode integer values in a way that would save bytes.
Only the first 7 bits of each byte is significant (right-justified; sort of like an ASCII byte).
So, if you have a 32-bit value, you have to unpack it into a series of 7-bit bytes.
Of course, you will have a variable number of bytes depending upon your integer.
To indicate which is the last byte of the series, you leave bit #7 clear.
In all of the preceding bytes, you set bit #7.

So, if an integer is between `0-127`, it can be represented as one byte.
Although VLQ can deal with numbers of arbitrary sizes, for this exercise we will restrict ourselves to only numbers that fit in a 32-bit unsigned integer.
Here are examples of integers as 32-bit values, and the variable length quantities that they translate to:

```text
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
```

## Lessons learned

- **Avoiding aliasing & type instability in `encode`:** Returning `vnum` directly on the single-byte fast path aliased the caller's vector and returned `Vector{T}` instead of `Vector{UInt8}` (masked by an abstract `::Vector{<: Unsigned}` return annotation). Dropping the fast path and the abstract return-type annotation makes `encode` infer concrete `Vector{UInt8}` on all paths with no aliasing.
- **Generic signatures & `Bool <: Unsigned` guard:** Accepting `AbstractVector{<:Integer}` (instead of separate `Vector{<:Unsigned}` / `Vector{<:Signed}` methods) supports views (`@view`) and non-negative signed integers uniformly, validates `0 ≤ n ≤ typemax(UInt32)` for every element, and rejects `Bool` cleanly via a dedicated `encode(::AbstractVector{Bool})` dispatch.
- **Bitwise encoding & in-place reversal:** Replacing `%` / `+` and `push!(r_ary, reverse(ary)...)` splatting with bitwise `& 0x7f` / `| 0x80` and `reverse!(@view r_ary[start:end])` eliminates per-element temporary allocations and dynamic splat dispatch.
- **Single-pass Horner `decode`:** Replacing `get_boundaries` (`zip |> collect`, `filter`, `map`), `extract_slices`, `reverse`, and a mutating closure `λ` with a single `for b ∈ vnum` loop (`acc = (acc << SHIFT) | (b & KEEP1)`) removes all intermediate allocations and handles `AbstractVector{UInt8}` views directly.
- **Decoding boundary & overflow correctness:**
  - Empty input returns `UInt32[]` instead of throwing.
  - Checking `last(vnum) & MOD == MOD` catches trailing incomplete sequences (e.g. `[0x40, 0xff]`, `[0x81, 0x00, 0x80]`) that boundary-slicing previously dropped silently.
  - Guarding `acc > (typemax(UInt32) >> SHIFT)` before `acc << SHIFT` catches 32-bit overflow (`OverflowError`) instead of silently wrapping.
- **Docstrings & file naming:** Renamed `vlq.jl` to `variable-length-quantity.jl` so `tools/check.jl --jet` runs JET automatically, removed the file-top docstring accidentally attached to `const SHIFT`, and placed formatted docstrings directly above `encode` and `decode`.

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
