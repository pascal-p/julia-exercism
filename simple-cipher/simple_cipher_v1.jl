using Random

const ALPHA = "abcdefghijklmnopqrstuvwxyz0123456789"
const LEN_ALPHA = length(ALPHA)

const L2IX = Dict(k => v for (k, v) ∈ zip(collect(ALPHA), collect(0:(LEN_ALPHA-1))))
const IX2L = Dict(v => k for (k, v) ∈ L2IX)

const NON_ALPHA_REXP = r"[^a-zA-Z0-9]"

const LEN_GEN_KEY = 100

const T_IC = Tuple{Integer,AbstractChar}
const VT_IC = AbstractVector{<:T_IC}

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

@key_checker function encode(txt::AbstractString, key::Union{AbstractString,Nothing})
    xcode_fn(txt_filtered_to_vec(txt), key |> lowercase, encode_fn)
end

"""
    decode(txt::AbstractString, key::AbstractString)

Decode `txt` using the repeating alphanumeric substitution `key` (minimum
length 4, lowercase `[a-z0-9]`).
"""
decode(::AbstractString) = throw(ArgumentError("Expecting a key as well for decoding"))

@key_checker function decode(txt::AbstractString, key::AbstractString)
    xcode_fn(txt_filtered_to_vec(txt), key |> lowercase, decode_fn)
end

## Private helpers

generate_key() = Random.randstring(ALPHA, LEN_GEN_KEY)

xcode_fn(vtxt::VT_IC, key::AbstractString, fn) =
    fn.(vtxt, key) |> ixes -> map(ix -> IX2L[ix], ixes) |> a -> join(a)

function encode_fn(tuple::T_IC, key::AbstractString)
    (ix, ch) = tuple
    keylen = length(key)
    (L2IX[ch] + L2IX[key[key_index(ix, keylen)]]) % LEN_ALPHA
end

function decode_fn(tuple::T_IC, key::AbstractString)
    (ix, ch) = tuple
    keylen = length(key)
    mod((L2IX[ch] - L2IX[key[key_index(ix, keylen)]]), LEN_ALPHA)
end

@inline function txt_filtered_to_vec(txt::AbstractString)
    lowercase(txt) |> t -> replace(t, r"[^a-z0-9]" => "") |> t -> enumerate(t) |> collect
end

@inline key_index(ix::Integer, keylen::Integer) = mod1(ix, keylen)
