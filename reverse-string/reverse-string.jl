using Unicode

const TEST_GRAPHEMES = true

function myreverse(str::AbstractString)
    gs = collect(Unicode.graphemes(str))
    reverse!(gs)
    return join(gs)
end
