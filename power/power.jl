TInt = Tuple{Integer,Integer}

macro base_power(fn)
    if typeof(fn) == Expr
        local x = fn.args[1].args[1].args[2].args[1]  # fist arg. with type annotation
        local b = fn.args[1].args[1].args[3].args[1]

        # replace body
        fn.args[2] = quote
            ($x isa Bool || $b isa Bool) &&
                throw(ArgumentError("arguments must be non-boolean integers"))
            $b < 0 && throw(ArgumentError("exponent should be ≥ 0"))
            $x == 0 && $b == 0 && throw(ArgumentError("indeterminate form"))

            $b == 0 && return (one($x), 0)

            $x == 0 && return (zero($x), 0)
            $x == 1 && return (one($x), 0)

            $b == 1 && return ($x, 0)
            $b == 2 && return ($x * $x, 1)

            $(fn.args[2])
        end
    end

    return fn
end

"""
  Compute xᵇ, where x and b are both integers, b ≥ 0
"""
@base_power function std_power(x::Integer, b::Integer)::TInt
    c, p = 1, x
    for i = 2:b
        p *= x
        c += 1
    end

    return (p, c)
end

@base_power function fast_power_rec(x::Integer, b::Integer)::TInt
    c = 0
    function f_power(x::Integer, b::Integer)::Integer
        b == 1 && return x

        c += 1
        y = x * x
        p = f_power(y, b ÷ 2)
        if isodd(b)
            c += 1
            return x * p
        end
        return p
    end

    return (f_power(x, b), c)
end

@base_power function fast_power(x::Integer, b::Integer)::TInt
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
