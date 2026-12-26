const VS = Vector{String}

const ANIMALS = String["fly", "spider", "bird", "cat", "dog", "goat", "cow", "horse"]

const TEMPLATES = Dict{Int,String}(
    1 => "I know an old lady who swallowed a ",
    -1 => "I don't know why she swallowed the fly. Perhaps she'll die.",
    2 => " that wriggled and jiggled and tickled inside her.",
    3 => "She swallowed the ",
    4 => " to catch the ",
    5 => "She swallowed the <s1> to catch the <s2>",
)

const SPEC = Dict{Int,Union{String,Nothing}}(
    1 => nothing,
    2 => "It wriggled and jiggled and tickled inside her.",
    3 => "How absurd to swallow a <s>!",
    4 => "Imagine that, to swallow a <s>!",
    5 => "What a hog, to swallow a <s>!",
    6 => "Just opened her throat and swallowed a <s>!",
    7 => "I don't know how she swallowed a <s>!",
    8 => "She's dead, of course!",
)


function recite(startv::Integer, endv::Integer)
    (startv isa Bool || endv isa Bool) &&
        throw(ArgumentError("Verse numbers must not be Bool."))
    1 ≤ startv ≤ endv ≤ length(ANIMALS) || throw(
        ArgumentError(
            "Invalid verse range ($startv, $endv); must satisfy 1 ≤ start ≤ end ≤ $(length(ANIMALS)).",
        ),
    )

    poem = String[]
    for ix ∈ Int(startv):Int(endv)
        ix > startv && push!(poem, "")
        append!(poem, strophe(ix))
    end

    poem
end

function strophe(startv::Integer)
    startv isa Bool && throw(ArgumentError("Verse number must not be Bool."))
    1 ≤ startv ≤ length(ANIMALS) ||
        throw(ArgumentError("Invalid verse $startv; must be in 1:$(length(ANIMALS))."))
    v = Int(startv)

    ## begin strophe
    a_strophe = VS([string(TEMPLATES[1], ANIMALS[v], ".")])

    if v == 8
        push!(a_strophe, SPEC[8]::String)
        return a_strophe
    end

    if v ≥ 2
        push!(a_strophe, replace(SPEC[v]::String, "<s>" => ANIMALS[v]))
    end

    if v ≥ 4
        ### "She swallowed the ANIMALS[v] to catch the ANIMALS[v - 1].",
        for ix ∈ v:-1:4
            push!(
                a_strophe,
                string(TEMPLATES[3], ANIMALS[ix], TEMPLATES[4], ANIMALS[ix-1], "."),
            )
        end
    end

    if v ≥ 3
        ## "She swallowed the " <bird> " to catch the " <spider> " that wriggled and jiggled
        ## and tickled inside her.",
        push!(
            a_strophe,
            string(TEMPLATES[3], ANIMALS[3], TEMPLATES[4], ANIMALS[2], TEMPLATES[2]),
        )
    end

    if v ≥ 2
        ## "She swallowed the spider to catch the fly."
        str = replace(replace(TEMPLATES[5], "<s1>" => ANIMALS[2]), "<s2>" => ANIMALS[1])
        push!(a_strophe, string(str, "."))
    end

    ## end strophe:
    ## "I don't know why she swallowed the fly. Perhaps she'll die."
    push!(a_strophe, TEMPLATES[-1])

    a_strophe
end
