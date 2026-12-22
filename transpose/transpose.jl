function transpose_strings(input::AbstractVector{<:AbstractString})
    isempty(input) && return String[]

    rows = [collect(s) for s in input]
    max_len = maximum(length, rows)
    iszero(max_len) && return String[]

    last_row = zeros(Int, max_len)
    for (ix, row) in enumerate(rows)
        for col in eachindex(row)
            last_row[col] = ix
        end
    end

    out = Vector{String}(undef, max_len)
    buf = IOBuffer()
    for col = 1:max_len
        for ix = 1:last_row[col]
            row = rows[ix]
            print(buf, col <= length(row) ? row[col] : ' ')
        end
        out[col] = String(take!(buf))
    end
    return out
end
