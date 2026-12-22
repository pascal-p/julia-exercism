const BOARD_DIM = 8

"""
    Queen{T<:Integer}(row::T, col::T)

Represent a chess queen at 1-based board coordinates `(row, col)` with
`1 ≤ row, col ≤ BOARD_DIM`. Rejects `Bool` and out-of-bounds coordinates
with `ArgumentError`.
"""
struct Queen{T<:Integer}
    _r::T
    _c::T

    function Queen{T}(row::T, col::T) where {T<:Integer}
        check_coord(row, col)
        new(row, col)
    end
end

"""
    Queen(row::Integer, col::Integer)

Construct a `Queen`, promoting mixed integer coordinate types via
`promote_type`. Rejects `Bool` and out-of-bounds coordinates with
`ArgumentError`.
"""
function Queen(row::Integer, col::Integer)
    (row isa Bool || col isa Bool) && throw(ArgumentError("Coordinates must not be Bool"))
    T = promote_type(typeof(row), typeof(col))
    Queen{T}(T(row), T(col))
end

"""
    get_pos(q::Queen)

Return the `(row, col)` coordinate tuple of queen `q`.
"""
get_pos(q::Queen) = (q._r, q._c)

"""
    same_col(q::Queen, oq::Queen)

Return `true` if queens `q` and `oq` occupy the same column.
"""
same_col(q::Queen, oq::Queen) = q._c == oq._c

"""
    same_row(q::Queen, oq::Queen)

Return `true` if queens `q` and `oq` occupy the same row.
"""
same_row(q::Queen, oq::Queen) = q._r == oq._r

"""
    same_diag(q::Queen, oq::Queen)

Return `true` if queens `q` and `oq` lie on the same diagonal.
Uses addition only (`r₁ + c₁ == r₂ + c₂` or `r₁ + c₂ == r₂ + c₁`) to avoid
signed/unsigned underflow and overflow across integer types.
"""
same_diag(q::Queen, oq::Queen) =
    q._r + q._c == oq._r + oq._c || q._r + oq._c == oq._r + q._c

"""
    can_attack(q::Queen, oq::Queen)

Return `true` if queens `q` and `oq` can attack each other (same row, column,
or diagonal). Throws `ArgumentError` if both queens occupy the same square.
"""
function can_attack(q::Queen, oq::Queen)
    get_pos(q) == get_pos(oq) &&
        throw(ArgumentError("Other queen cannot be at the same position"))

    same_col(q, oq) || same_row(q, oq) || same_diag(q, oq)
end

"""
    check_coord(r::Integer, c::Integer)

Validate that coordinates `r` and `c` are non-`Bool` integers in `1:BOARD_DIM`.
Throws `ArgumentError` otherwise.
"""
function check_coord(r::Integer, c::Integer)
    for x ∈ (r, c)
        x isa Bool && throw(ArgumentError("Coordinates must not be Bool"))
        1 ≤ x ≤ BOARD_DIM || throw(ArgumentError("Position not in given board"))
    end
end
