_is_valid_char(ch::AbstractChar) = 'A' ≤ ch ≤ 'Z' || 'a' ≤ ch ≤ 'z' || ch == ' '

_check_valid(ch::AbstractChar) =
    _is_valid_char(ch) || throw(ArgumentError("Not a valid character: $(repr(ch))"))

function _write_run!(io::IOBuffer, ch::AbstractChar, count::Int)
    count > 1 && print(io, count)
    write(io, ch)
end

"""
    encode(str::AbstractString) -> String

Compress `str` using run-length encoding.

Only ASCII letters (`'A'..'Z'`, `'a'..'z'`) and spaces (`' '`) are valid;
any other character throws an `ArgumentError`.
"""
function encode(str::AbstractString)
    peeled = Iterators.peel(str)
    isnothing(peeled) && return ""

    pch, rest = peeled
    _check_valid(pch)
    io = IOBuffer()
    count = 1

    for cch ∈ rest
        _check_valid(cch)
        if cch == pch
            count += 1
        else
            _write_run!(io, pch, count)
            count, pch = 1, cch
        end
    end

    _write_run!(io, pch, count)
    String(take!(io))
end

"""
    decode(str::AbstractString) -> String

Decompress a run-length encoded string `str`.

Only ASCII digits (repeat counts), ASCII letters (`'A'..'Z'`, `'a'..'z'`),
and spaces (`' '`) are valid; invalid characters or a trailing count with no
following character throw an `ArgumentError`. Counts exceeding `typemax(Int)`
throw an `OverflowError`.
"""
function decode(str::AbstractString)
    isempty(str) && return ""

    io = IOBuffer()
    count = 0
    has_count = false

    for cch ∈ str
        if '0' ≤ cch ≤ '9'
            count = Base.checked_add(Base.checked_mul(count, 10), Int(cch - '0'))
            has_count = true
        elseif _is_valid_char(cch)
            reps = has_count ? count : 1
            for _ ∈ 1:reps
                write(io, cch)
            end
            count = 0
            has_count = false
        else
            throw(ArgumentError("Not a valid character: $(repr(cch))"))
        end
    end

    has_count && throw(ArgumentError("Trailing count with no character: $count"))
    String(take!(io))
end
