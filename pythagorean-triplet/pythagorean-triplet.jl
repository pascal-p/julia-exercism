struct Triplet{T<:Integer}
    x::T
    y::T
    z::T
end

function Base.show(io::IO, t::Triplet)
    print(io, "($(t.x), $(t.y), $(t.z))")
end

function to_tuple(t::Triplet)
    return (t.x, t.y, t.z)
end

function ptriplets(n::T) where {T<:Integer}
    triples = Triplet{T}[]
    ncand = 0
    n < 5 && return triples, 0, 0

    oneT = one(T)
    twoT = T(2)
    t_max = isqrt(n ÷ twoT)
    for t ∈ oneT:t_max
        t₂ = t * t
        s_max = isqrt(n - t₂)
        for s ∈ (t+oneT):twoT:s_max
            gcd(s, t) != oneT && continue

            ncand += 1
            s₂ = s * s
            c = s₂ + t₂
            a, b = minmax(s₂ - t₂, (s * t) << 1)
            push!(triples, Triplet(a, b, c))
        end
    end

    return triples, length(triples), ncand
end

##
## relevant to exercism context (Pythagorean Triplet)
##
function pythagorean_triplets(n::T) where {T<:Integer}
    triples = NTuple{3,T}[]
    (n < 12 || isodd(n)) && return triples

    oneT = one(T)
    twoT = T(2)
    half = n ÷ twoT
    m_max = isqrt(half)

    for m ∈ twoT:m_max
        half % m != zero(T) && continue
        q = half ÷ m
        r = q >> trailing_zeros(q)
        r ≤ m && continue

        # Odd divisors s of r with m < s < 2m and gcd(m, s) == 1.
        s_lo = iseven(m) ? m + oneT : m + twoT
        s_hi = min(m + m - oneT, r)
        s_lo > s_hi && continue

        d_lo = r ÷ (m + m) + oneT
        iseven(d_lo) && (d_lo += oneT)
        d_hi = (r - oneT) ÷ m
        iseven(d_hi) && (d_hi -= oneT)
        d_lo > d_hi && continue

        m₂ = m * m
        if s_hi - s_lo ≤ d_hi - d_lo
            for s ∈ s_lo:twoT:s_hi
                (r % s != zero(T) || gcd(m, s) != oneT) && continue
                k = q ÷ s
                t = s - m
                t₂ = t * t
                a, b = minmax(k * (m₂ - t₂), k * (twoT * m * t))
                c = k * (m₂ + t₂)
                push!(triples, (a, b, c))
            end
        else
            for d ∈ d_lo:twoT:d_hi
                r % d != zero(T) && continue
                s = r ÷ d
                gcd(m, s) != oneT && continue
                k = q ÷ s
                t = s - m
                t₂ = t * t
                a, b = minmax(k * (m₂ - t₂), k * (twoT * m * t))
                c = k * (m₂ + t₂)
                push!(triples, (a, b, c))
            end
        end
    end

    sort!(triples)
    return triples
end
