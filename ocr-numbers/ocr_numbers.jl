abstract type OCRStrategy end

struct PartitionStrategy <: OCRStrategy end  # Option A: Iterators.partition + zip
struct NextIndStrategy <: OCRStrategy end    # Option B: nextind + SubString

const DEFAULT_STRATEGY = PartitionStrategy()

const VS = AbstractVector{<:AbstractString}

const NL, NC = 4, 3  # NL ≡ number of lines(rows), NC ≡ number of col(umn)s

const FLIP_DIGIT_MAP = Dict{NTuple{NL,String},Char}(
    (" _ ", "| |", "|_|", "   ") => '0',
    ("   ", "  |", "  |", "   ") => '1',
    (" _ ", " _|", "|_ ", "   ") => '2',
    (" _ ", " _|", " _|", "   ") => '3',
    ("   ", "|_|", "  |", "   ") => '4',
    (" _ ", "|_ ", " _|", "   ") => '5',
    (" _ ", "|_ ", "|_|", "   ") => '6',
    (" _ ", "  |", "  |", "   ") => '7',
    (" _ ", "|_|", "|_|", "   ") => '8',
    (" _ ", "|_|", " _|", "   ") => '9',
)


"""
    convert(vstr::AbstractVector{<:AbstractString}, strategy::OCRStrategy = DEFAULT_STRATEGY) -> String

Convert a 3×4 ASCII-art OCR grid into its decimal string representation.

Multiple 4-row bands are joined with commas (`','`), and unrecognizable
3×4 cells are decoded as `'?'`. Throws `ArgumentError` if `vstr` is empty,
if the number of rows is not a multiple of `NL` (4), or if rows do not all
share the same character length that is a multiple of `NC` (3).

`strategy` selects the row-chunking implementation:
- `PartitionStrategy()` (default): lazy UTF-8-aware `Iterators.partition` + `zip`.
- `NextIndStrategy()`: explicit UTF-8 byte-index stepping via `nextind` + `SubString`.
"""
function convert(vstr::VS, strategy::OCRStrategy = DEFAULT_STRATEGY)::String
    isempty(vstr) && throw(ArgumentError("Empty string"))

    # check number of lines is a multiple of NL(=4)
    length(vstr) % NL == 0 ||
        throw(ArgumentError("input should be of length n, where n is a multiple of $(NL)"))

    # check each column length is the same (here nc) and is a multiple of of NC(=3)
    nc = length(first(vstr))  # length of first columns

    (nc % NC == 0 && same_rows_len(@view(vstr[2:end]), nc)) || throw(
        ArgumentError(
            "rows of input should be of length n, where n is a multiple of $(NC)",
        ),
    )
    # NOTE: @view(vstr[2:end]) ≡ view(vstr, 2:lastindex(vstr)) ...

    (decode_band(band, strategy) for band ∈ Iterators.partition(vstr, NL)) |>
    s -> join(s, ',')
end

decode_band(band::VS, ::PartitionStrategy) =
    (lookup(digit) for digit ∈ zip(Iterators.partition.(band, NC)...)) |> join

decode_band(band::VS, ::NextIndStrategy) =
    (lookup(digit) for digit ∈ zip(row_chunks.(band, NC)...)) |> join

function row_chunks(s::AbstractString, nc::Int)
    chunks = SubString{String}[]
    ix = firstindex(s)
    while ix <= lastindex(s)
        jx = nextind(s, ix, nc - 1)   # byte index of the nc-th char in this chunk
        push!(chunks, SubString(s, ix, jx))
        ix = nextind(s, jx)           # byte index of the next chunk's start
    end
    chunks
end

lookup(tstr::NTuple{NL,<:AbstractString}) = get(FLIP_DIGIT_MAP, tstr, '?')

same_rows_len(vstr::VS, nc::Int)::Bool = all(s -> length(s) == nc, vstr)
