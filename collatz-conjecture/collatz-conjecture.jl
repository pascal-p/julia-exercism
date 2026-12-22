collatz_steps(::Bool) = throw(ArgumentError("n must be an integer, not Bool"))

function collatz_steps(n::BigInt)
    n > 0 || throw(DomainError(n, "n must be > 0"))
    _collatz_steps(n)
end

function collatz_steps(n::Integer)
    n > 0 || throw(DomainError(n, "n must be > 0"))
    _collatz_steps(UInt128(n))
end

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
