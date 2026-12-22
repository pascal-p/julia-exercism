"""
Assume input contains only valid score with defined letters from 'A'..'Z'
"""

function transform_v1(input::AbstractDict)::Dict{AbstractChar,Int}
    ninput = Dict{AbstractChar,Int}()

    for (k, vs) in input
        ## elegant:
        # ninput = merge(ninput, Dict(lowercase(v) => k for v in vs))

        ## more efficient
        ## for v in lowercase.(vs); ninput[v] = k; end
        for v in vs
            ninput[lowercase(v)] = k
        end
    end

    return ninput
end

function transform(input::AbstractDict{K}) where {K}
    V = isconcretetype(K) ? K : Int
    output = Dict{Char,V}()
    for (score, letters) ∈ input, letter ∈ letters
        output[lowercase(letter)] = score
    end
    output
end
