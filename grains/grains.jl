const LIM = 64

function _check_square(square::Integer)
    1 ≤ square ≤ LIM || throw(DomainError(square, "square must be between 1 and $LIM"))
    Int(square)
end

on_square(::Bool) = throw(ArgumentError("square must be an integer, not Bool"))

"""Calculate the number of grains on square `square`."""
function on_square(square::Integer)
    sq = _check_square(square)
    UInt64(1) << (sq - 1)
end

total_after(::Bool) = throw(ArgumentError("square must be an integer, not Bool"))

"""Calculate the total number of grains after square `square`."""
function total_after(square::Integer)
    sq = _check_square(square)
    typemax(UInt64) >> (LIM - sq)
end
