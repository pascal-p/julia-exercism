const LIM = 64

function _check_square(square::Integer)
    1 ≤ square ≤ LIM || throw(DomainError(square, "square must be between 1 and $LIM"))
    Int(square)
end

on_square(::Bool) = throw(ArgumentError("square must be an integer, not Bool"))

"""
    on_square(square::Integer) -> UInt64

Calculate the number of grains on chessboard square `square` (`1 ≤ square ≤ 64`).
Throws `DomainError` if `square ∉ 1:64`, or `ArgumentError` if `square` is a `Bool`.
"""
on_square(square::Integer) = UInt64(1) << (_check_square(square) - 1)

total_after(::Bool) = throw(ArgumentError("square must be an integer, not Bool"))

"""
    total_after(square::Integer) -> UInt64

Calculate the total number of grains on chessboard squares 1 through `square` (`1 ≤ square ≤ 64`).
Right-shifts `typemax(UInt64)` so `total_after(64) == 2^64 - 1` without intermediate overflow.
Throws `DomainError` if `square ∉ 1:64`, or `ArgumentError` if `square` is a `Bool`.
"""
total_after(square::Integer) = typemax(UInt64) >> (LIM - _check_square(square))
