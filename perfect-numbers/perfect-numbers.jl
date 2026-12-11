# Nicomachus' classification of natural numbers via their aliquot sum:
#   1. Sum proper divisors of n (without allocating an array)
#   2. Classify as perfect (==), abundant (>), or deficient (<)

for (fun, op, rel) in (
    (:isperfect, ==, "equals `n`"),
    (:isabundant, >, "is greater than `n`"),
    (:isdeficient, <, "is less than `n`"),
)
    doc = """
        $(fun)(n::Integer) -> Bool

    Return `true` if the aliquot sum (sum of proper divisors) of natural number `n`
    $(rel). Throws `DomainError` if `n` is a `Bool` or `n ≤ 0`.
    """
    @eval begin
        @doc $doc function $fun(n::Integer)::Bool
            check_domain(n)

            ($op)(Σ_proper_divisors(n), n)
        end
    end
end

check_domain(b::Bool) =
    throw(DomainError(b, "Expecting a strictly positive integer,  got a boolean value"))

check_domain(n::Integer) =
    n ≤ 0 && throw(DomainError(n, "Expecting a strictly positive integer,  got $(n)"))

"""
    Σ_proper_divisors(n::Integer)

Compute the aliquot sum (sum of all positive proper divisors strictly less than `n`)
in ``O(\\sqrt{n})`` time without allocating an array of divisors.

Returns `zero(widen(n))` for `n == 1` and accumulates in `widen(typeof(n))` to avoid
overflow for abundant numbers near `typemax(typeof(n))`.
"""
function Σ_proper_divisors(n::Integer)
    isone(n) && return zero(widen(n))

    limit = isqrt(n)
    sum_ = one(widen(n))

    for d ∈ oftype(n, 2):limit
        m, r = divrem(n, d)
        if iszero(r)
            sum_ += m == d ? d : d + m
        end
    end

    sum_
end
