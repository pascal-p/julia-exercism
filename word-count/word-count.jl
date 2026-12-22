# Matches ASCII words/numbers and contractions joined by single internal apostrophes.
const WORD_RE = r"[a-z0-9]+(?:'[a-z0-9]+)*"i

"""
    wordcount(sentence::AbstractString) -> Dict{String,Int}

Count case-insensitive occurrences of each word in `sentence`.

Words are ASCII alphanumeric sequences and contractions joined by single
internal apostrophes; all other punctuation and whitespace act as separators.
"""
function wordcount(sentence::AbstractString)
    counts = Dict{String,Int}()
    for m ∈ eachmatch(WORD_RE, sentence)
        w = lowercase(m.match)
        counts[w] = get(counts, w, 0) + 1
    end
    counts
end
