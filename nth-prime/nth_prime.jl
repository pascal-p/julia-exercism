module YaPrime

const _PRIMES = Int64[2, 3, 5, 7, 11, 13]

export _PRIMES, nth_prime
"""
    nth_prime(num::Integer) -> Int64

Return the `num`-th prime number using an incremental, cached odd-only sieve.
Throws `ArgumentError` if `num` is a `Bool` or `num ≤ 0`.

By the Prime Number Theorem, ``p_n \\sim n \\ln(n)``, and by Rosser–Schoenfeld
``p_n < n(\\ln n + \\ln\\ln n)`` for all ``n \\ge 6``.
"""
function nth_prime(num::Integer)
    num ≤ 0 && throw(ArgumentError("Argument should be >0"))

    n = length(YaPrime._PRIMES)
    (num ≤ n) && return YaPrime._PRIMES[num]

    lim = ceil(Int, num * (log(num) + log(log(num))))
    gen_primes_upto!(lim)
    YaPrime._PRIMES[num]
end

nth_prime(::Bool) = throw(ArgumentError("Expected a positive Integer"))

##
## Avoiding restarting from scratch the computation of primes
##
function gen_primes_upto!(n::Integer)
    last_prime = YaPrime._PRIMES[end]  ## starting from last calculated prime
    s = isqrt(n)
    last_prime < s && gen_primes_upto!(s)
    last_prime = YaPrime._PRIMES[end]
    n ≤ last_prime && return

    prime_ind = trues((n - last_prime) ÷ 2)
    m = length(prime_ind)

    ## now eliminate all multiples of the known primes (primes vector)
    ## from prime_ind (≡ prime candidates)
    for p ∈ @view(YaPrime._PRIMES[2:end])       ## rather than: YaPrime._PRIMES[2:end] as it implies a copy
        p * p > last_prime + 2m && break        ## we are done...
        ix, _ = next_prime(last_prime, m, p)    ## find next prime candidate index
        ix > m && continue
        (_v = view(prime_ind, ix:p:m)) .= false
    end

    ## finally combine
    for ix ∈ 1:m
        prime_ind[ix] && push!(_PRIMES, last_prime + 2ix)
    end
end

"""
find next prime, given last known prime so far
cp is a prime if it cannot be divided by any of the prime that precedes it
"""
@inline function next_prime(last_prime::Integer, m::Integer, p::Integer)
    ix = 1                            ## starting index for primes_ind
    cp = last_prime + 2               ## (possible) next candidate prime
    while ix ≤ m && cp % p ≠ 0
        ix += 1
        cp += 2
    end
    (ix, cp)
end

end # module
