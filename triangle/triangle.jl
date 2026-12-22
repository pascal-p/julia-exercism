function _unpack_sides(sides::Union{AbstractVector{<:Real},Tuple{Vararg{Real}}})
    length(sides) == 3 ||
        throw(ArgumentError("triangle requires exactly 3 sides, got $(length(sides))"))
    a, b, c = sides[1], sides[2], sides[3]
    (a isa Bool || b isa Bool || c isa Bool) &&
        throw(ArgumentError("triangle side lengths cannot be Bool"))
    promote(a, b, c)
end

function _is_valid_triangle(a::Real, b::Real, c::Real)::Bool
    (a > 0 && b > 0 && c > 0) || return false
    (isfinite(a) && isfinite(b) && isfinite(c)) || return false
    # Sort in registers (zero allocations) so 0 < a ≤ b ≤ c
    a > b && ((a, b) = (b, a))
    b > c && ((b, c) = (c, b))
    a > b && ((a, b) = (b, a))
    # Equivalent to a + b ≥ c, without integer overflow on a + b
    a ≥ c - b
end

function is_equilateral(sides::Union{AbstractVector{<:Real},Tuple{Vararg{Real}}})::Bool
    a, b, c = _unpack_sides(sides)
    _is_valid_triangle(a, b, c) && a == b == c
end

function is_isosceles(sides::Union{AbstractVector{<:Real},Tuple{Vararg{Real}}})::Bool
    a, b, c = _unpack_sides(sides)
    _is_valid_triangle(a, b, c) && (a == b || a == c || b == c)
end

function is_scalene(sides::Union{AbstractVector{<:Real},Tuple{Vararg{Real}}})::Bool
    a, b, c = _unpack_sides(sides)
    _is_valid_triangle(a, b, c) && a ≠ b && a ≠ c && b ≠ c
end
