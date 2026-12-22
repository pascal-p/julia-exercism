"""
    triangle(n::Integer) -> Vector{Vector{PT}}

Compute the first `n` rows of Pascal's triangle, where `PT = promote_type(typeof(n), Int)`.
Throws `DomainError` if `n < 0`, `ArgumentError` for `Bool`, and `OverflowError` if an
entry exceeds `typemax(PT)` (pass `BigInt(n)` for arbitrarily large triangles).
"""
function triangle(n::T) where {T<:Integer}
    n < 0 && throw(DomainError(n, "must be ≥ 0"))

    PT = promote_type(T, Int)

    iszero(n) && return Vector{PT}[]
    _triangle(PT(n))
end

triangle(::Bool) = throw(ArgumentError("Expect an Integer argument"))

function _triangle(n::PT) where {PT<:Integer}
    ary = Vector{Vector{PT}}(undef, n)  # a vector of empty rows, for now

    for ix ∈ 1:n
        row = Vector{PT}(undef, ix)
        row[1] = row[end] = one(PT)

        for jx ∈ 2:(ix-1) # to enter this loop we need ix > 2
            row[jx] = Base.checked_add(ary[ix-1][jx-1], ary[ix-1][jx])
        end

        ary[ix] = row
    end

    ary
end
