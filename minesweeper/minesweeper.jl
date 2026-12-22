const EMPTY_CELL = UInt8(' ')
const MINE_CELL = UInt8('*')

"""
    annotate(minefield::AbstractVector{<:AbstractString}) -> Vector{String}

Return a new minefield with each empty cell (`' '`) replaced by the count of
adjacent mines (`'*'`). Cells with zero adjacent mines remain blank, mines
remain `'*'`, and `minefield` is never mutated or aliased.

Throws `ArgumentError` if rows differ in length or contain characters other
than `' '` and `'*'`.
"""
function annotate(minefield::AbstractVector{<:AbstractString})::Vector{String}
    nr = length(minefield)
    nr == 0 && return String[]

    nc = ncodeunits(first(minefield))
    check_minefield(minefield, nc)
    nc == 0 && return fill("", nr)

    row_inds = axes(minefield, 1)
    result = Vector{String}(undef, nr)
    for (out_ix, ix) ∈ enumerate(row_inds)
        bytes = codeunits(minefield[ix])
        buf = Vector{UInt8}(undef, nc)
        for jx ∈ 1:nc
            if bytes[jx] == MINE_CELL
                buf[jx] = MINE_CELL
            else
                cnt = count_adjacent_mines(minefield, ix, jx, row_inds, nc)
                buf[jx] = cnt > 0 ? UInt8('0') + UInt8(cnt) : EMPTY_CELL
            end
        end
        result[out_ix] = String(buf)
    end
    result
end

"""
    annotate(minefield::AbstractVector) -> Vector{String}

Return a fresh `String[]` for empty untyped vectors (such as `[]`), or throw
`ArgumentError` if a non-empty vector contains non-string elements.
"""
annotate(minefield::AbstractVector)::Vector{String} =
    isempty(minefield) ? String[] : throw(ArgumentError("minefield rows must be strings"))

function check_minefield(minefield::AbstractVector{<:AbstractString}, nc::Integer)
    for line ∈ minefield
        ncodeunits(line) == nc ||
            throw(ArgumentError("minefield rows must have the same length"))
        for byte ∈ codeunits(line)
            (byte == EMPTY_CELL || byte == MINE_CELL) ||
                throw(ArgumentError("invalid character in minefield"))
        end
    end
end

function count_adjacent_mines(
    minefield::AbstractVector{<:AbstractString},
    row::Integer,
    col::Integer,
    row_inds::AbstractUnitRange{<:Integer},
    nc::Integer,
)::Int
    cnt = 0
    for rx ∈ max(first(row_inds), row-1):min(last(row_inds), row+1)
        bytes = codeunits(minefield[rx])
        for cx ∈ max(1, col-1):min(nc, col+1)
            (rx == row && cx == col) && continue
            bytes[cx] == MINE_CELL && (cnt += 1)
        end
    end
    cnt
end
