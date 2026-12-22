const BOARD_DIM = 8

struct Queen{T<:Integer}
    _r::T
    _c::T

    function Queen{T}(row::T, col::T) where {T<:Integer}
        check_coord(row, col)
        new(row, col)
    end
end

function Queen(row::Integer, col::Integer)
    (row isa Bool || col isa Bool) && throw(ArgumentError("Coordinates must not be Bool"))
    T = promote_type(typeof(row), typeof(col))
    Queen{T}(T(row), T(col))
end

get_pos(q::Queen) = (q._r, q._c)

same_col(q::Queen, oq::Queen) = q._c == oq._c
same_row(q::Queen, oq::Queen) = q._r == oq._r

function same_diag(q::Queen, oq::Queen)
    q._r + q._c == oq._r + oq._c || q._r + oq._c == oq._r + q._c
end

function can_attack(q::Queen, oq::Queen)::Bool
    get_pos(q) == get_pos(oq) &&
        throw(ArgumentError("Other queen cannot be at the same position"))

    same_col(q, oq) || same_row(q, oq) || same_diag(q, oq)
end

function check_coord(r::Integer, c::Integer)
    for x in (r, c)
        x isa Bool && throw(ArgumentError("Coordinates must not be Bool"))
        1 ≤ x ≤ BOARD_DIM || throw(ArgumentError("Position not in given board"))
    end
end
