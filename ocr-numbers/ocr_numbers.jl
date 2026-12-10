const VS = AbstractVector{<:AbstractString}

const NL, NC = 4, 3  # NL ≡ number of lines(rows), NC ≡ number of col(umn)s

const FLIP_DIGIT_MAP = Dict{NTuple{4,String},Int}(
    (" _ ", "| |", "|_|", "   ") => 0,
    ("   ", "  |", "  |", "   ") => 1,
    (" _ ", " _|", "|_ ", "   ") => 2,
    (" _ ", " _|", " _|", "   ") => 3,
    ("   ", "|_|", "  |", "   ") => 4,
    (" _ ", "|_ ", " _|", "   ") => 5,
    (" _ ", "|_ ", "|_|", "   ") => 6,
    (" _ ", "|_|", "|_|", "   ") => 8,
    (" _ ", "  |", "  |", "   ") => 7,
    (" _ ", "|_|", " _|", "   ") => 9,
)

function convert(vstr::VS)::String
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

    # join uses IOBuffer internally (O(n)) and handles commas between bands with no trailing-comma slicing
    join(
        (
            join(lookup(digit) for digit ∈ zip(Iterators.partition.(band, NC)...)) for
            band ∈ Iterators.partition(vstr, NL)
        ),
        ",",
    )
end

lookup(tstr::NTuple{NL,<:AbstractString}) = get(FLIP_DIGIT_MAP, tstr, '?')

same_rows_len(vstr::VS, nc::Int)::Bool = all(s -> length(s) == nc, vstr)
