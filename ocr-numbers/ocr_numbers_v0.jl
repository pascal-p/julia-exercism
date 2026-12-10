const VS = AbstractVector{<:AbstractString}

const NL, NC = 4, 3  # NL ≡ number of lines(rows), NC ≡ number of col(umn)s

const DIGIT_MAP = Dict{Integer,NTuple{NL,String}}(
    0 => (" _ ", "| |", "|_|", "   "),
    1 => ("   ", "  |", "  |", "   "),
    2 => (" _ ", " _|", "|_ ", "   "),
    3 => (" _ ", " _|", " _|", "   "),
    4 => ("   ", "|_|", "  |", "   "),
    5 => (" _ ", "|_ ", " _|", "   "),
    6 => (" _ ", "|_ ", "|_|", "   "),
    7 => (" _ ", "  |", "  |", "   "),
    8 => (" _ ", "|_|", "|_|", "   "),
    9 => (" _ ", "|_|", " _|", "   "),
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

    # rs = string(rs, ...) ⟹ reallocates rs on every digit (O(n²)).
    rs = ""
    for band ∈ Iterators.partition(vstr, NL)  # `band` is a 4-element view (SubArray) of rows
        for digit ∈ zip(Iterators.partition.(band, NC)...)  # where `digit` is NTuple{4,<:AbstractString}
            rs = string(rs, lookup(digit))
        end
        rs = string(rs, ",")
    end
    rs[1:(end-1)]
end

function lookup(tstr::NTuple{NL,<:AbstractString})::String
    for (k, v) ∈ DIGIT_MAP
        tstr == v && return "$(k)"
    end
    "?"
end

same_rows_len(vstr::VS, nc::Int)::Bool = all(s -> length(s) == nc, vstr)

## Original

# function convert(vstr::VS)::String
#     isempty(vstr) && throw(ArgumentError("Empty string"))

#     # check number of lines is a multiple of NL(=4)
#     length(vstr) % NL == 0 ||
#         throw(ArgumentError("input should be of length n, where n is a multiple of $(NL)"))

#     # check each column length is the same (here nc) and is a multiple of of NC(=3)
#     nc = length(first(vstr))  # length of first columns

#     (nc % NC == 0 && same_rows_len(@view(vstr[2:end]), nc)) || throw(
#         ArgumentError("rows of input should be of length n, where n is a multiple of $(NC)"),
#     )
#     # NOTE: @view(vstr[2:end]) ≡ view(vstr, 2:lastindex(vstr))

#     # dims ≡ 4 × 3n or dims ≡ 4m x 3n
#     dims = (nr = length(vstr), nc = nc) # length(vstr[1]))
#     rs = ""

#     # slicing by character position vstr[ix][c:(c+NC-1)] throws StringIndexError on NCulti-byte UTF-8 characters
#     for r ∈ 1:NL:(dims.nr-NL+1)
#         for c ∈ 1:NC:(dims.nc-NC+1)
#             rs = string(
#                 rs,
#                 lookup([
#                        vstr[ix][c:(c+NC-1)] for ix ∈ r:(r+NL-1)
#                 ])
#             )
#         end
#         rs = string(rs, ",")
#     end
#     rs[1:(end-1)]
# end
