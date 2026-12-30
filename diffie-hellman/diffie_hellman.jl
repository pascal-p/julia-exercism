function _is_prime(p::Integer)
    p ≤ 1 && return false
    p ≤ 3 && return true
    (iseven(p) || p % 3 == 0) && return false
    limit = isqrt(p)
    d = oftype(p, 5)
    while d ≤ limit
        (p % d == 0 || p % (d + 2) == 0) && return false
        d += 6
    end
    true
end

function private_key(p::T) where {T<:Integer}
    check_factor(p)
    rand(T(2):(p-one(T)))
end

function public_key(p::Integer, g::Integer, privkey::Integer)
    check_key(privkey, p)
    powermod(g, privkey, p)
end

function calc_secret(p::Integer, pub::Integer, priv::Integer)
    check_key(priv, p)
    check_key(pub, p)
    powermod(pub, priv, p)
end

function check_factor(p::Integer)
    (p ≤ 2 || !_is_prime(p)) && throw(ArgumentError("p must be a prime > 2"))
    nothing
end

function check_key(pkey::Integer, p::Integer)
    (p ≤ 2 || iseven(p) || pkey < 1 || pkey ≥ p) && throw(ArgumentError("Not a valid key"))
    nothing
end
