import Base: show

"""
    Triplet{T<:Integer}(x, y, z)

Immutable representation of a Pythagorean triplet `(x, y, z)` satisfying
`x < y < z` and `x² + y² = z²`.
"""
struct Triplet{T<:Integer}
    x::T
    y::T
    z::T
end

show(io::IO, t::Triplet) = print(io, "($(t.x), $(t.y), $(t.z))")

"""
    to_tuple(t::Triplet)

Convert a `Triplet` into a 3-tuple `(t.x, t.y, t.z)`.
"""
to_tuple(t::Triplet) = (t.x, t.y, t.z)

"""
    ptriplets(n::Integer)

Generate all primitive Pythagorean triplets with hypotenuse `c ≤ n` using
Euclid's formula (`s > t > 0`, `gcd(s, t) == 1`, opposite parity).

Returns `(triples, count, ncand)` where `triples::Vector{Triplet{T}}`.
"""
function ptriplets(n::T) where {T<:Integer}
    triples = Triplet{T}[]
    n < 5 && return triples, 0, 0

    ncand = 0
    oneT = one(T)
    twoT = T(2)
    t_max = isqrt(n ÷ twoT)
    for t ∈ oneT:t_max
        t₂ = t * t
        s_max = isqrt(n - t₂)
        for s ∈ (t+oneT):twoT:s_max
            gcd(s, t) ≠ oneT && continue

            ncand += 1
            s₂ = s * s
            c = s₂ + t₂
            a, b = minmax(s₂ - t₂, (s * t) << 1)
            push!(triples, Triplet(a, b, c))
        end
    end

    triples, length(triples), ncand
end

function _push_triplet!(
    triples::Vector{NTuple{3,T}},
    m::T,
    m₂::T,
    q::T,
    s::T,
) where {T<:Integer}
    k = q ÷ s
    t = s - m
    t₂ = t * t
    a, b = minmax(k * (m₂ - t₂), k * ((m * t) << 1))
    c = k * (m₂ + t₂)
    push!(triples, (a, b, c))
end

"""
    pythagorean_triplets(n::Integer)

Find all Pythagorean triplets `(a, b, c)` with `a < b < c`, `a² + b² = c²`,
and `a + b + c = n`, sorted in ascending order of `a`.

Uses Euclid's parameterization `2 k m (m + t) = n` (`m > t > 0`, `gcd(m, t) == 1`,
opposite parity), guaranteeing every triplet is generated once with no intermediate
overflow and concrete return type `Vector{NTuple{3,T}}`.
"""
function pythagorean_triplets(n::T) where {T<:Integer}
    triples = NTuple{3,T}[]
    (n < 12 || isodd(n)) && return triples

    oneT = one(T)
    twoT = T(2)
    half = n ÷ twoT
    m_max = isqrt(half)

    for m ∈ twoT:m_max
        half % m ≠ zero(T) && continue
        q = half ÷ m
        r = q >> trailing_zeros(q)
        r ≤ m && continue

        # Find odd s | r with m < s < 2m and gcd(m, s) == 1 (s = m + t).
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
                (r % s ≠ zero(T) || gcd(m, s) ≠ oneT) && continue
                _push_triplet!(triples, m, m₂, q, s)
            end
        else
            for d ∈ d_lo:twoT:d_hi
                r % d ≠ zero(T) && continue
                s = r ÷ d
                gcd(m, s) ≠ oneT && continue
                _push_triplet!(triples, m, m₂, q, s)
            end
        end
    end

    sort!(triples)
end
