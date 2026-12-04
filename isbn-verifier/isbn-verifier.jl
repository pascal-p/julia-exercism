#
# https://julialang.org/blog/2018/07/iterators-in-julia-0.7/
# https://docs.julialang.org/en/v1/base/collections/
# https://en.wikipedia.org/wiki/International_Standard_Book_Number
#

using Random

import Base: isvalid, show

const BASE_ISBN13 = (1, 3, 1, 3, 1, 3, 1, 3, 1, 3, 1, 3, 1)
const N_ATTEMPTS = 5  # Max. num of attempt for creating an ISBN code from a given prefix
const ISBN_LEN = 10
const ISBN13_LEN = 13

const ISBN_REXP = r"\A\d{9}(\d|X)\Z"
const ISBN13_REXP = r"\A\d{13}\Z"


abstract type AbstractISBN <: AbstractString end

struct ISBN <: AbstractISBN
    value::String

    function ISBN(cisbn::AbstractString)
        !isvalid(ISBN, cisbn) && throw(ArgumentError("$cisbn is NOT a valid ISBN"))
        new(replace(cisbn, '-' => ""))
    end
end

struct ISBN13 <: AbstractISBN
    value::String

    function ISBN13(isbn::ISBN)
        cisbn = string("978", isbn.value)
        new(string(cisbn[1:(ISBN13_LEN-1)], checksum(cisbn)))
    end

    function ISBN13(cisbn::AbstractString)
        !isvalid(ISBN13, cisbn) && throw(ArgumentError("$cisbn is NOT a valid ISBN13"))
        new(replace(cisbn, '-' => ""))
    end
end


"""
Generate a valid ISBN 10 given a valid prefix (in term of acceptable character: digit or X)
of length less than 10 or 13 if hyphen given
"""
function build_isbn10_from_prefix(prefix::AbstractString)
    cisbn = replace(prefix, '-' => "")
    n = length(cisbn)
    (n == 0 || n ≥ ISBN_LEN) && throw(ArgumentError("not a prefix!"))

    check_validity(cisbn, n)

    ## Compute partial sum, given prefix
    s = sum((ch - '0') * w for (ch, w) ∈ zip(cisbn, ISBN_LEN:-1:(ISBN_LEN-n+1)))

    buf = IOBuffer()
    print(buf, cisbn)
    m = ISBN_LEN - n
    for p ∈ m:-1:2
        i = rand(0:9)
        s += i * p
        print(buf, i)
    end

    check_digit = (11 - s % 11) % 11
    print(buf, check_digit == 10 ? 'X' : check_digit)
    return ISBN(String(take!(buf)))
end


"""
    build_isbn13_from_prefix(prefix::AbstractString)

Generate a valid `ISBN13` given a numeric prefix (prepends `"978"` if needed).
"""
function build_isbn13_from_prefix(prefix::AbstractString)
    cisbn = replace(prefix, '-' => "")
    n = length(cisbn)
    (n == 0 || n ≥ ISBN13_LEN) && throw(ArgumentError("not a prefix!"))

    check_validity13(cisbn, n)

    if !startswith(cisbn, "978")
        cisbn = string("978", cisbn)
        n += 3
        n ≥ ISBN13_LEN && throw(ArgumentError("not a prefix!"))
    end

    ## Compute partial sum, given prefix
    s = sum((ch - '0') * w for (ch, w) ∈ zip(cisbn, BASE_ISBN13[1:n]))

    buf = IOBuffer()
    print(buf, cisbn)
    for p ∈ BASE_ISBN13[(n+1):(ISBN13_LEN-1)]
        i = rand(0:9)
        s += i * p
        print(buf, i)
    end

    check_digit = (10 - s % 10) % 10
    print(buf, check_digit)
    return ISBN13(String(take!(buf)))
end


Base.iterate(iter::AbstractISBN) = iterate(iter.value)
Base.iterate(iter::AbstractISBN, i::Integer) = iterate(iter.value, i)
Base.length(iter::AbstractISBN) = length(iter.value)
Base.ncodeunits(iter::AbstractISBN) = ncodeunits(iter.value)
Base.codeunit(iter::AbstractISBN) = codeunit(iter.value)
Base.codeunit(iter::AbstractISBN, i::Integer) = codeunit(iter.value, i)
Base.isvalid(iter::AbstractISBN, i::Integer) = isvalid(iter.value, i)
Base.eltype(::Type{<:AbstractISBN}) = Char

function Base.show(io::IO, isbn::ISBN)
    v = isbn.value
    print(io, "$(v[1])-$(v[2:4])-$(v[5:9])-$(v[10])")
end

function Base.show(io::IO, isbn::ISBN13)
    v = isbn.value
    print(io, "$(v[1:3])-$(v[4])-$(v[5:7])-$(v[8:12])-$(v[13])")
end


Base.isvalid(::Type{ISBN}, isbn::AbstractString) = is_valid10(replace(isbn, '-' => ""))
Base.isvalid(::Type{ISBN13}, isbn::AbstractString) = is_valid13(replace(isbn, '-' => ""))
Base.isvalid(isbn::ISBN) = isvalid(ISBN, isbn.value)
Base.isvalid(isbn::ISBN13) = isvalid(ISBN13, isbn.value)


function is_valid13(isbn::AbstractString)
    length(isbn) == ISBN13_LEN || return false
    '0' ≤ isbn[end] ≤ '9' || return false

    check_digit = checksum(isbn)
    check_digit == -1 && return false

    return (isbn[end] - '0') == check_digit
end


"""
    is_valid10(isbn::AbstractString)

Return `true` if `isbn` (without hyphens) is a valid ISBN-10.
"""
function is_valid10(isbn::AbstractString)
    !occursin(ISBN_REXP, isbn) && return false

    # s2 is the running sum; s1 is the cumulative sum of s2
    s1 = s2 = 0
    for ch ∈ isbn
        s2 += ('0' ≤ ch ≤ '9') ? (ch - '0') : 10
        s1 += s2
    end

    return s1 % 11 == 0
end


"""
    checksum(isbn::AbstractString)

Compute the ISBN-13 check digit for a 13-digit string, or `-1` if invalid format.
"""
function checksum(isbn::AbstractString)
    !occursin(ISBN13_REXP, isbn) && return -1
    s = sum((ch - '0') * b for (ch, b) ∈ zip(isbn[1:(end-1)], BASE_ISBN13[1:(end-1)]))
    return (10 - s % 10) % 10
end


"""
    check_validity(cisbn::AbstractString, len::Integer)

Check validity of prefix in the context of building an ISBN-10 number.
"""
function check_validity(cisbn::AbstractString, len::Integer)
    for ch ∈ cisbn[1:(len-1)]
        !('0' ≤ ch ≤ '9') && throw(ArgumentError("not a valid prefix!"))
    end

    last_ch = cisbn[end]
    cond = if len < ISBN_LEN
        '0' ≤ last_ch ≤ '9'
    else
        '0' ≤ last_ch ≤ '9' || uppercase(last_ch) == 'X'
    end
    !cond && throw(ArgumentError("not a valid prefix!"))
end

"""
    check_validity13(cisbn::AbstractString, len::Integer)

Check validity of prefix in the context of building an ISBN-13 number.
"""
function check_validity13(cisbn::AbstractString, len::Integer)
    for ch ∈ cisbn
        !('0' ≤ ch ≤ '9') && throw(ArgumentError("not a valid prefix!"))
    end
end


macro isbn_str(isbn::String)
    return ISBN(isbn)
end


macro isbn13_str(isbn::String)
    return ISBN13(isbn)
end
