using Random

const ALPHA = "abcdefghijklmnopqrstuvwxyz0123456789"
const LEN_ALPHA = length(ALPHA)
const LEN_GEN_KEY = 100

"""
    @key_checker fn

Macro that injects key generation (when `key === nothing`) and validation
(length ≥ 4, lowercase ASCII alphanumeric) at the start of a function whose
2nd argument is `key`. Unwraps optional `where` and return-type `::` layers
and preserves hygiene via `esc`.
"""
macro key_checker(fn)
    (fn isa Expr && fn.head in (:function, :(=))) ||
        throw(ArgumentError("@key_checker must be applied to a function definition"))

    sig = fn.args[1]
    while sig isa Expr && sig.head in (:where, :(::))
        sig = sig.args[1]
    end
    (sig isa Expr && sig.head === :call && length(sig.args) ≥ 3) ||
        throw(ArgumentError("Expected a function with at least 2 arguments, got: $sig"))

    arg = sig.args[3]
    key = (arg isa Expr && arg.head === :(::)) ? arg.args[1] : arg

    genkey = :($key === nothing && ($key = generate_key()))
    checkkey = :(
        (length($key) < 4 || !all(c -> 'a' ≤ c ≤ 'z' || '0' ≤ c ≤ '9', $key)) &&
        throw(ArgumentError("$($key) must be alphanumeric and at least of length 4"))
    )

    fn.args[2] = Expr(:block, genkey, checkkey, fn.args[2])
    return esc(fn)
end

## Public API

"""
    encode(txt::AbstractString)
    encode(txt::AbstractString, key::Union{AbstractString,Nothing})

Encode `txt` with a repeating alphanumeric substitution `key` (minimum length 4,
lowercase `[a-z0-9]`). If `key` is omitted or `nothing`, generates a random
100-character key.
"""
encode(txt::AbstractString) = encode(txt, nothing)

@key_checker encode(txt::AbstractString, key::Union{AbstractString,Nothing}) =
    _xcode(txt, key, +)

"""
    decode(txt::AbstractString, key::AbstractString)

Decode `txt` using the repeating alphanumeric substitution `key` (minimum
length 4, lowercase `[a-z0-9]`).
"""
decode(::AbstractString) = throw(ArgumentError("Expecting a key as well for decoding"))

@key_checker decode(txt::AbstractString, key::AbstractString) = _xcode(txt, key, -)

## Private helpers

generate_key() = Random.randstring(ALPHA, LEN_GEN_KEY)

@inline function _char_ix(ch::AbstractChar)
    'a' ≤ ch ≤ 'z' && return ch - 'a'
    'A' ≤ ch ≤ 'Z' && return ch - 'A'
    '0' ≤ ch ≤ '9' && return 26 + (ch - '0')
    -1
end

function _xcode(txt::AbstractString, key::AbstractString, op)
    io = IOBuffer(; sizehint = ncodeunits(txt))
    keylen = ncodeunits(key)
    ix = 0

    for ch ∈ txt
        c_ix = _char_ix(ch)
        c_ix < 0 && continue

        ix += 1
        k_ix = _char_ix(key[mod1(ix, keylen)])
        out_ix = mod(op(c_ix, k_ix), LEN_ALPHA)
        write(io, ALPHA[out_ix+1])
    end

    String(take!(io))
end
