const VALID_CHARS = (' ', '*')

function annotate(minefield::AbstractVector{<:AbstractString})::Vector{String}
    nr = length(minefield)
    nr == 0 && return String[]

    nc = length(minefield[1])
    check_same_length(minefield, nc)
    check_invalid_chars(minefield)

    nc == 0 && return fill("", nr)

    result = Vector{String}(undef, nr)
    for r = 1:nr
        buf = Vector{UInt8}(undef, nc)
        for c = 1:nc
            if minefield[r][c] == '*'
                buf[c] = UInt8('*')
                continue
            end

            cnt = 0
            for (x, y) in neighbors(r, c, nr, nc)
                minefield[x][y] == '*' && (cnt += 1)
            end
            buf[c] = cnt > 0 ? UInt8('0' + cnt) : UInt8(' ')
        end
        result[r] = String(buf)
    end
    result
end

function annotate(minefield::AbstractVector)::Vector{String}
    isempty(minefield) && return String[]
    throw(ArgumentError("minefield rows must be strings"))
end

function check_same_length(minefield::AbstractVector{<:AbstractString}, nc::Integer)
    all(l -> length(l) == nc, minefield) ||
        throw(ArgumentError("Lines must have the same length"))
end

function check_invalid_chars(minefield::AbstractVector{<:AbstractString})
    for line in minefield, ch in line
        ch ∉ VALID_CHARS && throw(ArgumentError("Invalid character detected"))
    end
end

# returns a generator
function neighbors(row::Integer, col::Integer, nr::Integer, nc::Integer)
    (
        (r, c) for r ∈ (row-1):(row+1), c ∈ (col-1):(col+1) if
        1 ≤ r ≤ nr && 1 ≤ c ≤ nc && !(r == row && c == col)
    )
end
