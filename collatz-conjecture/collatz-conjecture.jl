"""
    collatz_steps(n::Integer) -> Int

Return the number of Collatz steps required to reach `1` starting from the
positive integer `n` (`n ÷ 2` when even, `3n + 1` when odd).

Fixed-width integer inputs are widened to `UInt128` and checked with
`Base.checked_mul` / `Base.checked_add`, throwing `OverflowError` rather than
silently wrapping. Pass a `BigInt` for arbitrary-precision trajectories.

Throws `DomainError` if `n ≤ 0` and `ArgumentError` if `n` is a `Bool`.
"""
function collatz_steps(n::BigInt)
    n > 0 || throw(DomainError(n, "n must be > 0"))
    _collatz_steps(n)
end

function collatz_steps(n::Integer)
    n > 0 || throw(DomainError(n, "n must be > 0"))
    _collatz_steps(UInt128(n))
end

collatz_steps(::Bool) = throw(ArgumentError("n must be an integer, not Bool"))

_next_collatz(n::BigInt) = isodd(n) ? 3n + 1 : n >> 1

function _next_collatz(n::Integer)
    isodd(n) ? Base.checked_add(Base.checked_mul(n, oftype(n, 3)), one(n)) : n >> 1
end

function _collatz_steps(n::Integer)
    n_step = 0
    while n > 1
        n = _next_collatz(n)
        n_step += 1
    end
    n_step
end
