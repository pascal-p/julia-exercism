function _power_base_case(x::T, b::Integer) where {T<:Integer}
    (x isa Bool || b isa Bool) &&
        throw(ArgumentError("arguments must be non-boolean integers"))
    b < 0 && throw(ArgumentError("exponent should be ≥ 0"))
    x == 0 && b == 0 && throw(ArgumentError("indeterminate form"))

    b == 0 && return (one(T), 0)
    x == 0 && return (zero(T), 0)
    x == 1 && return (one(T), 0)
    b == 1 && return (x, 0)
    b == 2 && return (x * x, 1)
    nothing
end

"""
    std_power(x::Integer, b::Integer)

Compute `x^b` by repeated multiplication for integers `x` and `b ≥ 0`.
Returns `(result, multiplications)`.
"""
function std_power(x::Integer, b::Integer)
    base_res = _power_base_case(x, b)
    base_res !== nothing && return base_res

    c, p = 1, x
    for _ ∈ 2:b
        p *= x
        c += 1
    end
    (p, c)
end

"""
    fast_power_rec(x::Integer, b::Integer)

Compute `x^b` by recursive binary exponentiation for integers `x` and `b ≥ 0`.
Returns `(result, multiplications)`.
"""
function fast_power_rec(x::Integer, b::Integer)
    base_res = _power_base_case(x, b)
    base_res !== nothing && return base_res

    c = 0
    function f_power(val::T, exp::Integer)::T where {T<:Integer}
        exp == 1 && return val
        c += 1
        p = f_power(val * val, exp ÷ 2)
        if isodd(exp)
            c += 1
            return val * p
        end
        p
    end
    (f_power(x, b), c)
end

"""
    fast_power(x::Integer, b::Integer)

Compute `x^b` by iterative binary exponentiation for integers `x` and `b ≥ 0`.
Returns `(result, multiplications)`.
"""
function fast_power(x::Integer, b::Integer)
    base_res = _power_base_case(x, b)
    base_res !== nothing && return base_res

    c = 0
    r = one(x)
    base = x
    exp = b
    have_r = false

    while exp > 0
        if isodd(exp)
            if have_r
                r *= base
                c += 1
            else
                r = base
                have_r = true
            end
        end
        exp ÷= 2
        if exp > 0
            base *= base
            c += 1
        end
    end
    (r, c)
end
