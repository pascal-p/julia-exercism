import Base: ==, hash, iszero, position

"""
    Heading

Cardinal compass heading (`NORTH`, `EAST`, `SOUTH`, `WEST`) ordered clockwise
as `0..3` so 90° turns reduce to bitwise modulo-4 arithmetic.
"""
@enum Heading::UInt8 NORTH = 0 EAST = 1 SOUTH = 2 WEST = 3

"""
    Point{T<:Integer}(x, y)

Immutable 2D integer grid coordinate `(x, y)` with value equality and hashing.
"""
struct Point{T<:Integer}
    x::T
    y::T

    function Point{T}(x, y) where {T<:Integer}
        (T === Bool || x isa Bool || y isa Bool) &&
            throw(ArgumentError("Point coordinates cannot be Bool"))
        new{T}(x, y)
    end
end

function Point(x::Integer, y::Integer)
    (x isa Bool || y isa Bool) && throw(ArgumentError("Point coordinates cannot be Bool"))
    Point{promote_type(typeof(x), typeof(y))}(x, y)
end

==(p::Point, q::Point) = p.x == q.x && p.y == q.y
hash(p::Point, h::UInt) = hash(p.y, hash(p.x, hash(:Point, h)))
iszero(p::Point) = iszero(p.x) && iszero(p.y)

"""
    Robot(pos, dir::Heading)

Mutable robot on an infinite 2D integer grid at position `pos` (either a
`Point` or a 2-tuple `(x, y)`) facing compass heading `dir`.
"""
mutable struct Robot{T<:Integer}
    pos::Point{T}
    dir::Heading
end

Robot(pos::Tuple{Integer,Integer}, dir::Heading) = Robot(Point(pos...), dir)

"""
    heading(r::Robot)

Return the current compass `Heading` of robot `r`.
"""
heading(r::Robot) = r.dir

"""
    position(r::Robot)

Return the current `Point` position of robot `r`.
"""
position(r::Robot) = r.pos

"""
    turn_right!(r::Robot)

Rotate robot `r` 90° clockwise in place and return `r`.
"""
function turn_right!(r::Robot)
    r.dir = Heading((UInt8(r.dir) + 0x01) & 0x03)
    r
end

"""
    turn_left!(r::Robot)

Rotate robot `r` 90° counter-clockwise in place and return `r`.
"""
function turn_left!(r::Robot)
    r.dir = Heading((UInt8(r.dir) - 0x01) & 0x03)
    r
end

"""
    advance!(r::Robot)

Move robot `r` one unit forward in its current `Heading` and return `r`.
"""
function advance!(r::Robot{T}) where {T<:Integer}
    p = r.pos
    δ = one(T)
    r.pos = if r.dir == NORTH
        Point(p.x, p.y + δ)
    elseif r.dir == EAST
        Point(p.x + δ, p.y)
    elseif r.dir == SOUTH
        Point(p.x, p.y - δ)
    else
        Point(p.x - δ, p.y)
    end
    r
end

"""
    move!(r::Robot, instructions::AbstractString)

Execute a sequence of `'A'` (advance), `'L'` (turn left), and `'R'` (turn right)
instructions on robot `r` in place (case-insensitive) and return `r`.

Validates all instructions before mutating `r`, throwing `ArgumentError` without
partial mutation if any invalid character is present.
"""
function move!(r::Robot, instructions::AbstractString)
    for ch ∈ instructions
        uppercase(ch) ∈ ('A', 'L', 'R') || throw(
            ArgumentError("Invalid instruction: $(repr(ch)) (expected 'A', 'L', or 'R')"),
        )
    end

    for ch ∈ instructions
        u = uppercase(ch)
        if u == 'A'
            advance!(r)
        elseif u == 'L'
            turn_left!(r)
        else
            turn_right!(r)
        end
    end
    r
end
