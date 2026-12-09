"""
    cipher_text(plain_txt::AbstractString; sep::Char = ' ')

Encode `plain_txt` using the classic Crypto Square cipher: normalize to
lowercase ASCII alphanumeric characters, arrange into an `r × c` rectangle
(`c ≥ r`, `c - r ≤ 1`), and read down the columns left-to-right in `c` chunks
of length `r` separated by `sep` (padding short trailing columns with `sep`).

# Example
```julia
cipher_text("If man was meant to stay on the ground, god would have given us roots.")
# => "imtgdvs fearwer mayoogo anouuio ntnnlvt wttddes aohghn  sseoau "
```
"""
function cipher_text(plain_txt::AbstractString; sep::Char = ' ')
    norm_txt = normalize_src(plain_txt)
    n = ncodeunits(norm_txt)
    n == 0 && return ""

    r, c = square_coeff(n)

    io = IOBuffer(; sizehint = c * r + c - 1)
    for col ∈ 1:c
        col > 1 && write(io, sep)
        for row ∈ 0:(r-1)
            idx = col + row * c
            write(io, idx ≤ n ? norm_txt[idx] : sep)
        end
    end

    String(take!(io))
end

"""
    normalize_src(plain_txt::AbstractString)

Return a lowercase ASCII alphanumeric `String` containing only `'a'..'z'` and
`'0'..'9'` characters from `plain_txt`.
"""
function normalize_src(plain_txt::AbstractString)
    io = IOBuffer(; sizehint = ncodeunits(plain_txt))
    for ch ∈ plain_txt
        if 'a' ≤ ch ≤ 'z' || '0' ≤ ch ≤ '9'
            write(io, ch)
        elseif 'A' ≤ ch ≤ 'Z'
            write(io, lowercase(ch))
        end
    end
    String(take!(io))
end

"""
    square_coeff(n::Integer)

Return `(r, c)` for the smallest rectangle covering `n ≥ 0` characters such
that `c ≥ r` and `c - r ≤ 1`.
"""
function square_coeff(n::Integer)
    n < 0 && throw(DomainError(n, "n must be non-negative"))
    s = isqrt(n)
    s * s ≥ n && return (s, s)
    s * (s + 1) ≥ n && return (s, s + 1)
    (s + 1, s + 1)
end
