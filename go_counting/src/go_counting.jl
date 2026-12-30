const BLACK = 'B'
const WHITE = 'W'
const NONE = ' '

TT = UInt8

struct Point
    x::TT
    y::TT
end

SP = Set{Union{Point,Nothing}}
VP = Vector{Union{Point,Nothing}}

struct GoBoard
    board::Vector{String}
    x_lim::TT
    y_lim::TT

    function GoBoard(board::Vector{String})
        isempty(board) && throw(ArgumentError("Board must not be empty"))
        y_lim = length(board)
        x_lim = length(board[1])
        x_lim == 0 && throw(ArgumentError("Board rows must not be empty"))
        for row in board
            length(row) == x_lim ||
                throw(ArgumentError("Board rows must have equal length"))
            for ch in row
                ch in (BLACK, WHITE, NONE) ||
                    throw(ArgumentError("Invalid cell character: $ch"))
            end
        end
        c_board = [board...]
        new(c_board, x_lim, y_lim)
    end
end

## Public API

"""
    territory(goboard::GoBoard, x::TT, y::TT)::Tuple{Char, SP}

Find the owner and the territories given a coordinate (x, y) on the board

Return a tuple, the first element being the owner of that area.  One of "W", "B", "".
The second being a set of coordinates, representing the owner's territories.

# Examples
```jldoctest; setup = :(board = GoBoard(["  B  ", " B B ", "B W B", " W W ", "  W  "]))
julia> territory(board, 3, 4)
(WHITE, Set([Point(3, 4)]))
```
"""
function territory(goboard::GoBoard, x::TT, y::TT)::Tuple{Char,SP}

    (!(1 ≤ x ≤ goboard.x_lim) || !(1 ≤ y ≤ goboard.y_lim)) &&
        throw(ArgumentError("Invalid coordinate"))

    goboard.board[y][x] != NONE && return (NONE, Set{Point}())

    get_territory(goboard, Point(x, y))
end

function territory(goboard::GoBoard, x::Integer, y::Integer)
    (!(1 ≤ x ≤ goboard.x_lim) || !(1 ≤ y ≤ goboard.y_lim)) &&
        throw(ArgumentError("Invalid coordinate"))
    territory(goboard, TT(x), TT(y))
end

territory(goboard::GoBoard, p::Point)::Tuple{Char,SP} = territory(goboard, p.x, p.y)

"""
    territories(goboard::GoBoard)::Dict{String, Set{Point}}

Find the owners and the territories of the whole board
Returns A dictionary whose key being the owner, i.e. "W", "B", "".
The value being a set of coordinates owned by the owner.

# Examples
```jldoctest; setup = :(board = GoBoard([" BW ", " BW "]))
julia> hres = territories(board)
```
"""
function territories(goboard::GoBoard)::Dict{Char,Set{Point}}
    hres = Dict{Char,Set{Point}}(
        BLACK => Set{Point}(),
        WHITE => Set{Point}(),
        NONE => Set{Point}(),
    )

    done = Set{Point}()
    for cpoint ∈ (Point(x, y) for x ∈ 1:goboard.x_lim, y ∈ 1:goboard.y_lim)
        cpoint ∈ done && continue
        color, territry = territory(goboard, cpoint)
        union!(hres[color], territry)
        union!(done, territry)
    end

    hres
end

##
## Private Helpers
##
function get_neighbors(goboard::GoBoard, x::TT, y::TT)::Vector{Union{Point,Nothing}}
    [Point(x - 1, y), Point(x + 1, y), Point(x, y - 1), Point(x, y + 1)] |>
    l -> filter((p::Point) -> (1 ≤ p.x ≤ goboard.x_lim) && (1 ≤ p.y ≤ goboard.y_lim), l)
end

function get_color_partition(goboard::GoBoard, neighbors::VP)::Dict{Char,TT}
    count = Dict{Char,TT}(BLACK => 0, NONE => 0, WHITE => 0)
    for p ∈ neighbors
        count[goboard.board[p.y][p.x]] += 1
    end
    count
end

function get_territory(goboard::GoBoard, start::Point)::Tuple{Char,SP}
    visited = Set{Point}([start])
    queue = Point[start]
    has_black = false
    has_white = false

    while !isempty(queue)
        p = pop!(queue)
        for nb ∈ get_neighbors(goboard, p.x, p.y)
            cell = goboard.board[nb.y][nb.x]
            if cell == BLACK
                has_black = true
            elseif cell == WHITE
                has_white = true
            elseif nb ∉ visited
                push!(visited, nb)
                push!(queue, nb)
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
