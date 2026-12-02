const M = 26
const GROUP_SIZE = 5

"""
    @coprime_checker fn

Macro that injects a coprimality check (`iscoprime(Int(mod(α, M)))`) as the
first statement of a function whose 2nd argument is the multiplicative key `α`.
Unwraps optional `where` and return-type `::` signature layers and preserves
macro hygiene via `esc`.
"""
macro coprime_checker(fn)
    (fn isa Expr && fn.head in (:function, :(=))) ||
        throw(ArgumentError("@coprime_checker must be applied to a function definition"))

    # Unwrap optional `where` and return-type `::` layers to reach `:call`
    sig = fn.args[1]
    while sig isa Expr && sig.head in (:where, :(::))
        sig = sig.args[1]
    end
    (sig isa Expr && sig.head === :call && length(sig.args) ≥ 3) ||
        throw(ArgumentError("Expected a function with at least 2 arguments, got: $sig"))

    # Extract 2nd parameter name whether typed (`α::Integer`) or untyped (`α`)
    arg = sig.args[3]
    var = (arg isa Expr && arg.head === :(::)) ? arg.args[1] : arg

    check = :(
        iscoprime(Int(mod($var, M))) ||
        throw(ArgumentError("$($var) and M=$M are not coprime"))
    )
    fn.args[2] = Expr(:block, check, fn.args[2])
    return esc(fn)
end

##
## Public
##
"""
    encode(plain::AbstractString, α::Integer, β::Integer)

Encode `plain` using the affine cipher `E(x) = (α * x + β) mod 26` over ASCII
Latin letters. Digits `0`–`9` are preserved, case is normalized to lowercase,
non-alphanumeric/non-ASCII characters are ignored, and output is grouped in
blocks of 5 separated by spaces. Throws `ArgumentError` if `α` and `26` are
not coprime.
"""
@coprime_checker function encode(plain::AbstractString, α::Integer, β::Integer)
    α, β = Int(mod(α, M)), Int(mod(β, M))
    _affine(plain, α, β; group = true)
end

"""
    decode(ciphered::AbstractString, α::Integer, β::Integer)

Decode `ciphered` using the inverse affine map `D(y) = α⁻¹ * (y - β) mod 26`.
Throws `ArgumentError` if `α` and `26` are not coprime.
"""
@coprime_checker function decode(ciphered::AbstractString, α::Integer, β::Integer)
    α, β = Int(mod(α, M)), Int(mod(β, M))
    α_inv = mod(xgcd(α, M)[2], M)
    # D(y) = α⁻¹ * (y - β) mod M = (α⁻¹ * y + (-α⁻¹ * β)) mod M
    _affine(ciphered, α_inv, mod(-α_inv * β, M); group = false)
end

##
## Internals
##
function _affine(src::AbstractString, α::Int, β::Int; group::Bool)
    io = IOBuffer(; sizehint = ncodeunits(src))
    count = 0

    for ch ∈ src
        out = if '0' ≤ ch ≤ '9'
            ch
        elseif 'a' ≤ ch ≤ 'z' || 'A' ≤ ch ≤ 'Z'
            'a' + mod(α * (lowercase(ch) - 'a') + β, M)
        else
            continue
        end

        group && count > 0 && count % GROUP_SIZE == 0 && (write(io, ' '))

        write(io, out)
        count += 1
    end

    String(take!(io))
end

"""
    xgcd(x::Integer, y::Integer)

Extended Euclidean algorithm returning `(g, x₀, y₀)` such that
`x₀ * x + y₀ * y == g == gcd(x, y)`.
"""
@inline function xgcd(x::Integer, y::Integer)
    x₀, x₁, y₀, y₁ = 0, 1, 1, 0
    while x ≠ 0
        (q, x), y = divrem(y, x), x
        y₀, y₁ = y₁, y₀ - q * y₁
        x₀, x₁ = x₁, x₀ - q * x₁
    end

    (y, x₀, y₀)
end

iscoprime(x::Integer)::Bool = xgcd(x, M)[1] == 1
