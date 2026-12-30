const BLACK = 'B'
const WHITE = 'W'
const NONE = ' '

const TT = UInt8

"""
    Point(x, y)

A 1-based `(x, y)` coordinate on a [`GoBoard`](@ref), where `x` is the column
and `y` is the row.
"""
struct Point
    x::TT
    y::TT
end

"""
    GoBoard(rows::AbstractVector{<:AbstractString})

A rectangular Go board whose cells are `'B'` (`BLACK`), `'W'` (`WHITE`), or
`' '` (`NONE`). Throws `ArgumentError` if `rows` is empty, jagged, exceeds
`typemax(TT)` in either dimension, or contains invalid characters.
"""
struct GoBoard
    board::Vector{String}
    x_lim::TT
    y_lim::TT

    function GoBoard(rows::AbstractVector{<:AbstractString})
        isempty(rows) && throw(ArgumentError("Board must not be empty"))
        y_lim = length(rows)
        x_lim = length(rows[1])
        x_lim > 0 || throw(ArgumentError("Board rows must not be empty"))
        (x_lim ≤ typemax(TT) && y_lim ≤ typemax(TT)) ||
            throw(ArgumentError("Board dimensions must be ≤ $(Int(typemax(TT)))"))
        for row ∈ rows
            length(row) == x_lim ||
                throw(ArgumentError("Board rows must have equal length"))
            for ch ∈ row
                ch ∈ (BLACK, WHITE, NONE) ||
                    throw(ArgumentError("Invalid cell character: $ch"))
            end
        end
        new(String.(rows), TT(x_lim), TT(y_lim))
    end
end

## Public API

"""
    territory(goboard::GoBoard, x::Integer, y::Integer)
    territory(goboard::GoBoard, p::Point)

Find the owner and connected empty territory containing coordinate `(x, y)`.

Returns a `(owner, points)` tuple where `owner::Char` is one of `BLACK` (`'B'`),
`WHITE` (`'W'`), or `NONE` (`' '`), and `points::Set{Point}` is the set of empty
intersections in that territory (empty if `(x, y)` holds a stone).
Throws `ArgumentError` if `(x, y)` is outside the board.
"""
function territory(goboard::GoBoard, x::TT, y::TT)
    (1 ≤ x ≤ goboard.x_lim && 1 ≤ y ≤ goboard.y_lim) ||
        throw(ArgumentError("Invalid coordinate: ($x, $y)"))

    goboard.board[y][x] ≠ NONE && return (NONE, Set{Point}())

    _flood_territory(goboard, Point(x, y))
end

function territory(goboard::GoBoard, x::Integer, y::Integer)
    (1 ≤ x ≤ goboard.x_lim && 1 ≤ y ≤ goboard.y_lim) ||
        throw(ArgumentError("Invalid coordinate: ($x, $y)"))
    territory(goboard, TT(x), TT(y))
end

territory(goboard::GoBoard, p::Point) = territory(goboard, p.x, p.y)

"""
    territories(goboard::GoBoard)

Compute all territories on `goboard`.

Returns a `Dict{Char, Set{Point}}` mapping each of `BLACK`, `WHITE`, and `NONE`
to the union of empty intersections owned by that player (or unowned).
"""
function territories(goboard::GoBoard)
    hres = Dict{Char,Set{Point}}(
        BLACK => Set{Point}(),
        WHITE => Set{Point}(),
        NONE => Set{Point}(),
    )

    done = Set{Point}()
    for y ∈ TT(1):goboard.y_lim, x ∈ TT(1):goboard.x_lim
        goboard.board[y][x] ≠ NONE && continue
        cpoint = Point(x, y)
        cpoint ∈ done && continue
        owner, region = _flood_territory(goboard, cpoint)
        union!(hres[owner], region)
        union!(done, region)
    end

    hres
end

## Private Helpers

function _neighbors(goboard::GoBoard, x::TT, y::TT)
    nbs = Point[]
    sizehint!(nbs, 4)
    x > 1 && push!(nbs, Point(x - TT(1), y))
    x < goboard.x_lim && push!(nbs, Point(x + TT(1), y))
    y > 1 && push!(nbs, Point(x, y - TT(1)))
    y < goboard.y_lim && push!(nbs, Point(x, y + TT(1)))
    nbs
end

function _flood_territory(goboard::GoBoard, start::Point)
    visited = Set{Point}([start])
    stack = Point[start]
    has_black = false
    has_white = false

    while !isempty(stack)
        p = pop!(stack)
        for nb ∈ _neighbors(goboard, p.x, p.y)
            cell = goboard.board[nb.y][nb.x]
            if cell == BLACK
                has_black = true
            elseif cell == WHITE
                has_white = true
            elseif nb ∉ visited
                push!(visited, nb)
                push!(stack, nb)
            end
        end
    end

    owner = if has_black && !has_white
        BLACK
    elseif has_white && !has_black
        WHITE
    else
        NONE
    end
    (owner, visited)
end
