const NT_RANGE = NamedTuple{(:_start, :_end),Tuple{Tuple{Int,Int},Tuple{Int,Int}}}

# All 8 search directions as (row_step, col_step): N, NE, E, SE, S, SW, W, NW
const DIRECTIONS = ((-1, 0), (-1, 1), (0, 1), (1, 1), (1, 0), (1, -1), (0, -1), (-1, -1))

"""
    WordSearch(grid::AbstractVector{<:AbstractString})

Construct a rectangular character-grid word search puzzle from `grid`.
Throws `ArgumentError` if `grid` is empty, has empty rows, or has ragged row lengths.
"""
struct WordSearch
    grid::Matrix{Char}

    function WordSearch(grid::AbstractVector{<:AbstractString})
        isempty(grid) && throw(ArgumentError("grid must not be empty"))
        rows = [collect(row) for row ∈ grid]
        nrows, ncols = length(rows), length(rows[1])
        ncols == 0 && throw(ArgumentError("grid rows must not be empty"))
        all(r -> length(r) == ncols, rows) ||
            throw(ArgumentError("all grid rows must have the same length"))

        mat = Matrix{Char}(undef, nrows, ncols)
        for rx ∈ 1:nrows, cx ∈ 1:ncols
            mat[rx, cx] = rows[rx][cx]
        end
        new(mat)
    end
end

"""
    find(ws::WordSearch, words::AbstractVector{<:AbstractString}) -> Union{Nothing,Dict{Symbol,NT_RANGE}}

Search `ws` in all 8 directions for each word in `words`. Returns a `Dict` mapping each found
word (as a `Symbol`) to `(_start = (row, col), _end = (row, col))`, or `nothing` if none are found.
"""
function find(ws::WordSearch, words::AbstractVector{<:AbstractString})
    result = Dict{Symbol,NT_RANGE}()
    for word ∈ words
        loc = find_word(ws, word)
        loc !== nothing && (result[Symbol(word)] = loc)
    end
    isempty(result) ? nothing : result
end

"""
    find_word(ws::WordSearch, word::AbstractString) -> Union{Nothing,NT_RANGE}

Locate the first occurrence of `word` in `ws` along any of the 8 compass directions.
Returns `(_start = (r₁, c₁), _end = (r₂, c₂))` or `nothing` if not found.
"""
function find_word(ws::WordSearch, word::AbstractString)::Union{Nothing,NT_RANGE}
    chars = collect(word)
    isempty(chars) && return nothing

    n = length(chars)
    nrows, ncols = size(ws.grid)

    for rx ∈ 1:nrows, cx ∈ 1:ncols
        ws.grid[rx, cx] ≠ chars[1] && continue
        n == 1 && return (_start = (rx, cx), _end = (rx, cx))

        for (dr, dc) ∈ DIRECTIONS
            end_r = rx + (n - 1) * dr
            end_c = cx + (n - 1) * dc
            (1 ≤ end_r ≤ nrows && 1 ≤ end_c ≤ ncols) || continue

            if all(kx -> ws.grid[rx+kx*dr, cx+kx*dc] == chars[kx+1], 1:(n-1))
                return (_start = (rx, cx), _end = (end_r, end_c))
            end
        end
    end

    nothing
end
