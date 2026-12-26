import Base: ==, hash, iszero, position

@enum Heading::UInt8 NORTH = 0 EAST = 1 SOUTH = 2 WEST = 3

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

mutable struct Robot{T<:Integer}
    pos::Point{T}
    dir::Heading
end

Robot(pos::Tuple{Integer,Integer}, dir::Heading) = Robot(Point(pos...), dir)

heading(r::Robot) = r.dir
position(r::Robot) = r.pos

function turn_right!(r::Robot)
    r.dir = Heading((UInt8(r.dir) + 0x01) & 0x03)
    return r
end

function turn_left!(r::Robot)
    r.dir = Heading((UInt8(r.dir) - 0x01) & 0x03)
    return r
end

function advance!(r::Robot{T}) where {T<:Integer}
    p = r.pos
    δ = one(T)
    if r.dir == NORTH
        r.pos = Point(p.x, p.y + δ)
    elseif r.dir == EAST
        r.pos = Point(p.x + δ, p.y)
    elseif r.dir == SOUTH
        r.pos = Point(p.x, p.y - δ)
    else
        r.pos = Point(p.x - δ, p.y)
    end
    return r
end

function move!(r::Robot, instructions::AbstractString)
    for ch ∈ instructions
        u = uppercase(ch)
        if u != 'A' && u != 'L' && u != 'R'
            throw(
                ArgumentError(
                    "Invalid instruction: $(repr(ch)) (expected 'A', 'L', or 'R')",
                ),
            )
        end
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
    return r
end
