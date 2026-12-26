const VERSES = (
    (animal = "fly", comment = ""),
    (animal = "spider", comment = "It wriggled and jiggled and tickled inside her."),
    (animal = "bird", comment = "How absurd to swallow a bird!"),
    (animal = "cat", comment = "Imagine that, to swallow a cat!"),
    (animal = "dog", comment = "What a hog, to swallow a dog!"),
    (animal = "goat", comment = "Just opened her throat and swallowed a goat!"),
    (animal = "cow", comment = "I don't know how she swallowed a cow!"),
    (animal = "horse", comment = "She's dead, of course!"),
)

const SPIDER_CLAUSE = " that wriggled and jiggled and tickled inside her"
const ENDING = "I don't know why she swallowed the fly. Perhaps she'll die."

"""
    recite(startv::Integer, endv::Integer)

Return a `Vector{String}` containing verses `startv` through `endv` of
"I Know an Old Lady Who Swallowed a Fly", separated by blank lines (`""`).

Throws `ArgumentError` if either argument is a `Bool` or if
`1 ≤ startv ≤ endv ≤ 8` does not hold.
"""
function recite(startv::Integer, endv::Integer)
    (startv isa Bool || endv isa Bool) &&
        throw(ArgumentError("Verse numbers must not be Bool."))
    1 ≤ startv ≤ endv ≤ length(VERSES) || throw(
        ArgumentError(
            "Invalid verse range ($startv, $endv); must satisfy 1 ≤ start ≤ end ≤ $(length(VERSES)).",
        ),
    )

    poem = String[]
    first_v, last_v = Int(startv), Int(endv)
    for ix ∈ first_v:last_v
        ix > first_v && push!(poem, "")
        _append_strophe!(poem, ix)
    end
    poem
end

"""
    strophe(verse::Integer)

Return a `Vector{String}` containing the lines of verse `verse` (`1 ≤ verse ≤ 8`).
Throws `ArgumentError` if `verse` is a `Bool` or out of bounds.
"""
function strophe(verse::Integer)
    verse isa Bool && throw(ArgumentError("Verse number must not be Bool."))
    1 ≤ verse ≤ length(VERSES) ||
        throw(ArgumentError("Invalid verse $verse; must be in 1:$(length(VERSES))."))
    _append_strophe!(String[], Int(verse))
end

function _append_strophe!(lines::Vector{String}, verse::Int)
    entry = VERSES[verse]
    push!(lines, "I know an old lady who swallowed a $(entry.animal).")
    isempty(entry.comment) || push!(lines, entry.comment)
    verse == length(VERSES) && return lines

    for ix ∈ verse:-1:2
        predator = VERSES[ix].animal
        prey = VERSES[ix-1].animal
        suffix = ix == 3 ? SPIDER_CLAUSE : ""
        push!(lines, "She swallowed the $predator to catch the $prey$suffix.")
    end
    push!(lines, ENDING)
    lines
end
