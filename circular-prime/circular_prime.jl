const FIRST_PRIME = [2, 3, 5, 7, 11, 13, 17, 19]

"""
    Sieve{T}(cp::Vector{T}, flag::Vector{Bool}, n::T)

Data structure for the sieve of Eratosthenes over candidate primes `cp` up to `n`.
"""
struct Sieve{T}
    n::T                 ## limit
    np::T                ## number of primes
    lastp::T             ## last prime in our list
    cp::Vector{T}
    flag::Vector{Bool}

    function Sieve{T}(cp::Vector{T}, flag::Vector{Bool}, n::T) where {T}
        @assert n > 2

        nflag = if length(flag) < length(cp)
            nf = fill(true, length(cp)) ## make defensive copy of flag
            copyto!(nf, flag)
            nf
        else
            copy(flag)
        end

        eratosthenes!(cp, nflag, n)
        np = sum(nflag)

        lastp = one(T)                   ## find last prime in the list
        for ix ∈ length(nflag):-1:1
            if nflag[ix]
                lastp = cp[ix]
                break
            end
        end

        new(n, np, lastp, cp, nflag)
    end
end

"""
    prime_list(s::Sieve{T}) -> Vector{T}

Return a vector of all primes stored in sieve `s`.
"""
function prime_list(s::Sieve{T}) where {T}
    jx, primes = one(T), Vector{T}(undef, s.np)
    for ix ∈ eachindex(s.cp)
        if s.flag[ix]
            primes[jx] = s.cp[ix]
            jx += 1
        end
    end
    primes
end

## iterator
Base.collect(s::Sieve{T}) where {T} = prime_list(s)

function Base.iterate(iter::Sieve{T}, state = (iter.cp[1], 1)) where {T}
    prime, ix = state

    prime === nothing && return nothing     ## are we done?
    prime == iter.lastp &&                  ## is it the last prime?
        return (iter.lastp, (nothing, ix))

    ix += 1                                 ## next prime
    while ix < length(iter.flag)
        iter.flag[ix] && break
        ix += 1
    end

    (prime, (iter.cp[ix], ix))
end

Base.length(iter::Sieve{T}) where {T} = iter.np
Base.eltype(iter::Sieve{T}) where {T} = T

"""
    is_prime(s::Sieve{T}, n::T) -> Bool

Return `true` if `n` is prime according to sieve `s`, using binary search over `s.cp`.
"""
function is_prime(s::Sieve{T}, n::T) where {T}
    @assert n ≤ s.n "Expected n:$(n) to be ≤ $(s.n)"
    n < 2 && return false
    ix = searchsortedfirst(s.cp, n)
    ix ≤ length(s.cp) && s.cp[ix] == n && return s.flag[ix]
    false
end

## ================================================================
##
## Client portion
##
## ================================================================

function _sieve_flags(limit::Int)
    flags = fill(true, limit)
    limit ≥ 1 && (flags[1] = false)
    for p ∈ 2:isqrt(limit)
        if @inbounds flags[p]
            @inbounds for m ∈ (p*p):p:limit
                flags[m] = false
            end
        end
    end
    flags
end

function _has_only_odd_nonfive_digits(p::Integer)
    while p > 0
        p, d = divrem(p, 10)
        (d == 5 || iseven(d)) && return false
    end
    true
end

"""
    circular_prime(n::Integer)

Return the count of circular primes `≤ n` (primes for which every digit rotation
is also prime, even when a rotation exceeds `n`).
"""
function circular_prime(n::Integer)
    n < 2 && return zero(n)
    max_p = iseven(n) ? n - 1 : n
    limit = max(n, 10^ndigits(max_p) - 1)
    flags = _sieve_flags(Int(limit))

    cnt = zero(n)
    for p ∈ 2:Int(n)
        @inbounds flags[p] || continue
        p ≥ 10 && !_has_only_odd_nonfive_digits(p) && continue

        all_primes = true
        for cp ∈ rotation(p)
            if !@inbounds flags[cp]
                all_primes = false
                break
            end
        end
        all_primes && (cnt += one(n))
    end
    cnt
end

"""
    eratosthenes!(cp::Vector{T}, flag::Vector{Bool}, n::Integer)

Eliminate composite candidates in `cp` up to `n` in place using `flag`.
"""
function eratosthenes!(cp::Vector{T}, flag::Vector{Bool}, n::Integer) where {T}
    length(cp) < 9 && return nothing
    ix_pf = 2
    pf = cp[ix_pf]               ## first odd prime factor 3 at pos. 2

    while pf * pf ≤ n
        ix = 9                   ## starting at cp[9] ≡ 23 - first candidate prime to test

        found_multiple = false
        while ix ≤ length(cp)
            if cp[ix] == pf
                # NO-OP
            elseif cp[ix] % pf == 0  ## eliminate all candidate prime multiples of pf
                flag[ix] = false
                found_multiple = true
            elseif !found_multiple
                ix += 1              ## try to find a multiple
                continue
            end

            ix += pf
        end

        ix_pf += 1
        while ix_pf ≤ length(flag) && !flag[ix_pf]
            ix_pf += 1
        end
        ix_pf > length(cp) && break

        pf = cp[ix_pf]
    end
    nothing
end

"""
    rotation(p::T) -> Vector{T}

Return all unique cyclic base-10 digit rotations of positive integer `p`.
"""
function rotation(p::T) where {T<:Integer}
    len = ndigits(p)
    pow10 = T(10)^(len - 1)
    n = p
    v = Vector{T}(undef, len)
    v[1] = n

    for ix ∈ 2:len
        q, r = divrem(n, pow10)
        n = 10r + q
        v[ix] = n
    end

    unique(v)
end
