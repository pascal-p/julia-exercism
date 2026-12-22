const Sides = Union{AbstractVector{<:Real},Tuple{Vararg{Real}}}

function _unpack_sides(sides::Sides)
    length(sides) == 3 ||
        throw(ArgumentError("triangle requires exactly 3 sides, got $(length(sides))"))
    a, b, c = sides
    (a isa Bool || b isa Bool || c isa Bool) &&
        throw(ArgumentError("triangle side lengths cannot be Bool"))
    promote(a, b, c)
end

function _is_valid_triangle(a::Real, b::Real, c::Real)::Bool
    (a > 0 && b > 0 && c > 0) || return false
    (isfinite(a) && isfinite(b) && isfinite(c)) || return false
    # Sort in registers (zero allocations) so 0 < a ≤ b ≤ c.
    a > b && ((a, b) = (b, a))
    b > c && ((b, c) = (c, b))
    a > b && ((a, b) = (b, a))
    # Equivalent to a + b ≥ c, avoiding overflow on a + b (e.g. typemax(Int)).
    a ≥ c - b
end

"""
    is_equilateral(sides) -> Bool

Return `true` if `sides` (3 real numbers in a vector or tuple) forms a valid
equilateral triangle (all three sides equal, finite, and strictly positive).

Throws `ArgumentError` if `length(sides) ≠ 3` or if any side is a `Bool`.
"""
function is_equilateral(sides::Sides)::Bool
    a, b, c = _unpack_sides(sides)
    _is_valid_triangle(a, b, c) && a == b == c
end

"""
    is_isosceles(sides) -> Bool

Return `true` if `sides` (3 real numbers in a vector or tuple) forms a valid
isosceles triangle (at least two sides equal, finite, strictly positive, and
satisfying the triangle inequality `a + b ≥ c`).

Degenerate triangles (`a + b == c`) are treated as valid.
Throws `ArgumentError` if `length(sides) ≠ 3` or if any side is a `Bool`.
"""
function is_isosceles(sides::Sides)::Bool
    a, b, c = _unpack_sides(sides)
    _is_valid_triangle(a, b, c) && (a == b || a == c || b == c)
end

"""
    is_scalene(sides) -> Bool

Return `true` if `sides` (3 real numbers in a vector or tuple) forms a valid
scalene triangle (all three sides distinct, finite, strictly positive, and
satisfying the triangle inequality `a + b ≥ c`).

Degenerate triangles (`a + b == c`) are treated as valid.
Throws `ArgumentError` if `length(sides) ≠ 3` or if any side is a `Bool`.
"""
function is_scalene(sides::Sides)::Bool
    a, b, c = _unpack_sides(sides)
    _is_valid_triangle(a, b, c) && a ≠ b && a ≠ c && b ≠ c
end
