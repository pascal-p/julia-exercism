using Unicode: graphemes

const TEST_GRAPHEMES = true

"""
    myreverse(str::AbstractString) -> String

Return a new `String` with the grapheme clusters of `str` in reverse order.
"""
myreverse(str::AbstractString) = join(reverse!(collect(graphemes(str))))
