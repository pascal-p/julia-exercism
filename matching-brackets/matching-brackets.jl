const BRACKETS = ['[', ']', '{', '}', '(', ')']

## NOTE opening brackets at indexes which are odd (integer)
const OPENING_BRACKETS = [BRACKETS[ix] for ix = 1:2:length(BRACKETS)]
const CLOSING_BRACKETS = [BRACKETS[ix] for ix = 2:2:length(BRACKETS)]

const HSHMAP = Dict(ch => ix for (ix, ch) in enumerate(BRACKETS))  ## to detect matching pairs

"""
Checking for matching brackets
"""
function matching_brackets(expr::AbstractString)::Bool
    isempty(expr) && return true

    stack = Char[]
    for ch in expr
        ch ∉ BRACKETS && continue  ## non-brackets character are ignored...

        if ch ∈ OPENING_BRACKETS
            push!(stack, ch)
        elseif ch ∈ CLOSING_BRACKETS
            isempty(stack) && return false

            n_ch = pop!(stack)  ## get opening bracket
            HSHMAP[ch] - 1 ≠ HSHMAP[n_ch] && return false
        end
    end

    return isempty(stack)
end
