"""
   cipher_text("If man was meant to stay on the ground, nature would have given us roots.")
   == 'imtgtdes fearuhn  mayorau  anouevs  ntnnwer  wttdogo  aohnuio  ssealvt '
"""
function cipher_text(plain_txt::AbstractString; sep::Char = ' ')::AbstractString
    norm_txt, n = normalize_src(plain_txt)
    isempty(norm_txt) && (return "")

    r, c = square_coeff(n)

    segment_txt(norm_txt, c, r, n; sep = sep) |> chunks -> cipher_txt(chunks, c; sep = sep)
end

function normalize_src(plain_txt::AbstractString)::Tuple{AbstractString,Int}
    norm_txt = lowercase(plain_txt) |> s -> replace(s, r"[^a-z0-9]+" => "")
    n = length(norm_txt)

    (norm_txt, n)
end

function square_coeff(n::Int)::Tuple{Int,Int}
    s = isqrt(n)
    (c, r) = (0, 0)
    for (c_, r_) ∈ ((s, s), (s + 1, s), (s + 1, s + 1))
        c_ * r_ ≥ n && ((c, r) = (c_, r_); break)
    end

    (r, c)
end

function segment_txt(
    norm_txt::AbstractString,
    c::Int,
    r::Int,
    n::Int;
    sep::Char = ' ',
)::Vector{AbstractString}
    chunks = [norm_txt[ix:min(ix+c-1, n)] for ix = 1:c:n]

    if length(sep) > 0
        llc = length(chunks[end])
        chunks[end] = string(chunks[end], sep ^ (c - llc))
    end

    chunks
end

function cipher_txt(chunks::Vector{AbstractString}, c::Int; sep::Char = ' ')::AbstractString
    [foldl((str, s) -> string(str, s[ix]), chunks, init = "") for ix = 1:c] |> a -> join(a, sep)
end
