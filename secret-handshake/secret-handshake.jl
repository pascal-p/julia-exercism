const ACTIONS = ("wink", "double blink", "close your eyes", "jump")

secret_handshake(_::Bool) = throw(ArgumentError("Not implemented for boolean"))

"""
    secret_handshake(code::Integer)

Decode the lowest 5 bits of a non-negative integer `code` into a `Vector{String}`
of secret handshake actions:
- bit 0 (`1`): `"wink"`
- bit 1 (`2`): `"double blink"`
- bit 2 (`4`): `"close your eyes"`
- bit 3 (`8`): `"jump"`
- bit 4 (`16`): reverse the action order

Throws `ArgumentError` for negative integers, `Bool`, or non-integer inputs.
"""
function secret_handshake(code::Integer)
    code < 0 && throw(ArgumentError("code $(code) must be a non negative integer"))
    code == 0 && (return String[])

    # ix ∈ 1..4, 1 << (ix - 1)
    # ≡ 1 << 0 (=1₂ ⟹ 1), 1 << 1 (=10₂ ⟹ 2), 1 << 2 (=100₂ ⟹ 4), 1 << 3 (=1000₂ ⟹ 8)
    # 1 << 4 (=10000₂ ⟹ 16)
    actions =
        String[ACTIONS[ix] for ix ∈ eachindex(ACTIONS) if !iszero(code & (1 << (ix - 1)))]

    # Check the reverse bit (= 16) in O(1)
    (!iszero(code & 16) && reverse!(actions))

    actions
end

secret_handshake(t) = throw(ArgumentError("Not implemented for this type $(typeof(t))"))
