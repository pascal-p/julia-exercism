"""
    transpose_strings(input::AbstractVector{<:AbstractString}) -> Vector{String}

Transpose a vector of strings so rows become columns and columns become rows.

Rows shorter than a subsequent row are left-padded with spaces; no trailing
padding is added on the right, and spaces present in the input are preserved.
Unicode characters are indexed as `Char`s (not bytes or `textwidth`), and no
sentinel character is used.
"""
function transpose_strings(input::AbstractVector{<:AbstractString})
    isempty(input) && return String[]

    rows = [collect(s) for s ∈ input]
    max_len = maximum(length, rows)
    iszero(max_len) && return String[]

    # last_row[jx] is the deepest input row that has a character at column jx
    last_row = zeros(Int, max_len)
    for (ix, row) ∈ pairs(rows)
        for jx ∈ eachindex(row)
            last_row[jx] = ix
        end
    end

    out = Vector{String}(undef, max_len)
    buf = IOBuffer()
    for jx ∈ 1:max_len
        for ix ∈ 1:last_row[jx]
            row = rows[ix]
            print(buf, jx ≤ length(row) ? row[jx] : ' ')
        end
        out[jx] = String(take!(buf))
    end
    out
end
