using StableRNGs

struct YaMatrix{T<:Number}
    _content::Matrix{T}
    _shape::Tuple{Vararg{Int}}

    function YaMatrix{T}(shape::Tuple{Vararg{Int}}; seed = 0) where {T}
        if !(1 ≤ length(shape) ≤ 2)
            throw(ArgumentError("shape must have 1 or 2 dimensions, got $shape"))
        end
        if shape[1] < 1
            throw(ArgumentError("first dimension must be ≥ 1, got $(shape[1])"))
        end
        for n in shape
            if n < 0
                throw(ArgumentError("dimensions must be ≥ 0, got $shape"))
            end
        end

        rows = shape[1]
        cols = length(shape) == 1 ? 1 : shape[2]
        content =
            seed == 0 ? Matrix{T}(undef, rows, cols) : rand(StableRNG(seed), T, rows, cols)
        new(content, shape)
    end

    function YaMatrix{T}(input::AbstractString) where {T}
        lines = [strip(line) for line in eachsplit(input, '\n'; keepempty = false)]
        filter!(!isempty, lines)
        if isempty(lines)
            throw(ArgumentError("input string must not be empty"))
        end

        first_row = split(lines[1])
        nrows = length(lines)
        ncols = length(first_row)
        content = Matrix{T}(undef, nrows, ncols)

        for (jx, s) in enumerate(first_row)
            content[1, jx] = parse(T, s)
        end

        for ix = 2:nrows
            tokens = split(lines[ix])
            if length(tokens) != ncols
                throw(
                    DimensionMismatch(
                        "row $ix has $(length(tokens)) elements, expected $ncols",
                    ),
                )
            end
            for (jx, s) in enumerate(tokens)
                content[ix, jx] = parse(T, s)
            end
        end

        new(content, (nrows, ncols))
    end
end

shape(m::YaMatrix{T}) where {T} = m._shape

function row(m::YaMatrix{T}, ix::Int)::Vector{T} where {T}
    if !(1 ≤ ix ≤ size(m._content, 1))
        throw(BoundsError(m._content, (ix, :)))
    end
    m._content[ix, :]
end

function column(m::YaMatrix{T}, ix::Int)::Vector{T} where {T}
    if !(1 ≤ ix ≤ size(m._content, 2))
        throw(BoundsError(m._content, (:, ix)))
    end
    m._content[:, ix]
end
