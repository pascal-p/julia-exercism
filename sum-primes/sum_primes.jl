const _PRIMES_SRC = joinpath(@__DIR__, "..", "primes", "src")
_PRIMES_SRC ∈ LOAD_PATH || push!(LOAD_PATH, _PRIMES_SRC)
using YA_PRIMES

"""
    sum_primes(n::Integer)

Return the sum of all prime numbers `≤ n`. Returns `0` for `n ≤ 1` and
throws `ArgumentError` for non-integer or `Bool` arguments.
"""
function sum_primes(n::T) where {T<:Integer}
    n ≤ 1 && return zero(T)
    pr = Primes{T}(n)
    sum(pr)
end

sum_primes(::Bool) = throw(ArgumentError("Not an integer argument"))
sum_primes(::Any) = throw(ArgumentError("Not an integer argument"))
