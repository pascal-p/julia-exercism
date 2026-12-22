const Punctuation = ['\'', ':', ';', '?', '!', ',', '.']

function wordcount_v1(sentence::AbstractString)::Dict{AbstractString,Int}
    """
    Count the number of words in a given sentence
    Retuns a dictionary with the count by words
    """
    wc = Dict{AbstractString,Int}()

    ## define one liner to update dictionary/hash wc
    update_wc(word) = wc[word] = get(wc, word, 0) + 1

    for word in split(sentence, r"\t|\n|\s|,")
        word = strip(word, Punctuation) |> lowercase

        if occursin(r"\A[\w']+\z", word)
            update_wc(word)
        else
            ## word prefixed or suffixed with non-word?
            m = match(r"\A[^\w]*([\w']+)[^\w]*\z", word)

            ## then if match and not reduced to single quote, count it
            m !== nothing && m[1] != "'" && update_wc(m[1])
        end
    end

    return wc
end

const WORD_RE = r"[a-z0-9]+(?:'[a-z0-9]+)*"i

function wordcount(sentence::AbstractString)
    counts = Dict{String,Int}()
    for m ∈ eachmatch(WORD_RE, sentence)
        w = lowercase(m.match)
        counts[w] = get(counts, w, 0) + 1
    end
    counts
end
