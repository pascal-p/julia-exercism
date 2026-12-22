using StableRNGs

"""
    YaMatrix{T<:Number,N}

Matrix wrapper storing elements in a concrete `Matrix{T}` while preserving the
requested 1D or 2D `shape` tuple.
"""
struct YaMatrix{T<:Number,N}
    _content::Matrix{T}
    _shape::NTuple{N,Int}

    function YaMatrix{T}(shape::NTuple{N,Int}; seed = 0) where {T,N}
        1 ≤ N ≤ 2 || throw(ArgumentError("shape must have 1 or 2 dimensions, got $shape"))
        shape[1] ≥ 1 || throw(ArgumentError("first dimension must be ≥ 1, got $(shape[1])"))
        all(≥(0), shape) || throw(ArgumentError("dimensions must be ≥ 0, got $shape"))

        rows = shape[1]
        cols = N == 1 ? 1 : shape[2]
        content =
            seed == 0 ? Matrix{T}(undef, rows, cols) : rand(StableRNG(seed), T, rows, cols)
        new{T,N}(content, shape)
    end

    function YaMatrix{T}(input::AbstractString) where {T}
        lines = [strip(line) for line ∈ eachsplit(input, '\n'; keepempty = false)]
        filter!(!isempty, lines)
        isempty(lines) && throw(ArgumentError("input string must not be empty"))

        nrows = length(lines)
        first_row = parse.(T, eachsplit(lines[1]))
        ncols = length(first_row)
        content = Matrix{T}(undef, nrows, ncols)
        @views content[1, :] .= first_row

        for ix ∈ 2:nrows
            tokens = eachsplit(lines[ix])
            jx = 0
            for s ∈ tokens
                jx += 1
                jx ≤ ncols ||
                    throw(DimensionMismatch("row $ix has more than $ncols elements"))
                content[ix, jx] = parse(T, s)
            end
            jx == ncols ||
                throw(DimensionMismatch("row $ix has $jx elements, expected $ncols"))
        end

        new{T,2}(content, (nrows, ncols))
    end
end

"""
    shape(m::YaMatrix) -> NTuple{N,Int}

Return the shape tuple of `m`.
"""
shape(m::YaMatrix) = m._shape

"""
    row(m::YaMatrix{T}, ix::Integer) -> Vector{T}

Return a copy of row `ix` (1-indexed) from `m`. Throws `BoundsError` if `ix` is
out of range.
"""
function row(m::YaMatrix{T}, ix::Integer) where {T}
    1 ≤ ix ≤ size(m._content, 1) || throw(BoundsError(m._content, (ix, :)))
    m._content[ix, :]
end

"""
    column(m::YaMatrix{T}, ix::Integer) -> Vector{T}

Return a copy of column `ix` (1-indexed) from `m`. Throws `BoundsError` if `ix`
is out of range.
"""
function column(m::YaMatrix{T}, ix::Integer) where {T}
    1 ≤ ix ≤ size(m._content, 2) || throw(BoundsError(m._content, (:, ix)))
    m._content[:, ix]
end
