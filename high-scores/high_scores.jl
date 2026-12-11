const TScore = AbstractVector{<:Integer}

check_scores(::AbstractVector{Bool}) =
    throw(ArgumentError("scores must be integers, not booleans"))

function check_scores(scores::AbstractVector{<:Unsigned})
    isempty(scores) && throw(ArgumentError("scores must be a non-empty vector"))
    nothing
end

function check_scores(scores::AbstractVector{<:Integer})
    isempty(scores) && throw(ArgumentError("scores must be a non-empty vector"))
    any(<(0), scores) && throw(ArgumentError("scores must be non-negative integers"))
    nothing
end

"""
    @check_scores fn

Wrap a single-argument function definition `fn` to validate its `scores` argument
via `check_scores` before executing the function body.
"""
macro check_scores(fn::Expr)
    fn.head in (:function, :(=)) ||
        throw(ArgumentError("@check_scores expects a function definition"))

    # Unwrap optional `where` and return-type `::` layers to reach the call signature
    sig = fn.args[1]
    while sig isa Expr && sig.head ∈ (:where, :(::))
        sig = sig.args[1]
    end
    arg = sig.args[2]
    while arg isa Expr && arg.head ∈ (:kw, :(::))
        arg = arg.args[1]
    end

    fn.args[2] = quote
        check_scores($arg)
        $(fn.args[2])
    end
    return esc(fn)
end

"""
    latest(scores::AbstractVector{<:Integer})

Return the most recently added score (last element of `scores`).
Throws `ArgumentError` if `scores` is not a non-empty vector of non-negative integers.
"""
@check_scores latest(scores::TScore) = scores[end]
latest(::Any) = throw(ArgumentError("Expect a vector of non-negative integers"))

"""
    personal_best(scores::AbstractVector{<:Integer})

Return the highest score in `scores`.
Throws `ArgumentError` if `scores` is not a non-empty vector of non-negative integers.
"""
@check_scores personal_best(scores::TScore) = maximum(scores)
personal_best(::Any) = throw(ArgumentError("Expect a vector of non-negative integers"))

"""
    personal_top_3(scores::AbstractVector{<:Integer})

Return the top 3 highest scores in descending order (or all scores if fewer than 3)
in ``O(n)`` time via `partialsort`, without mutating `scores`.
Throws `ArgumentError` if `scores` is not a non-empty vector of non-negative integers.
"""
@check_scores personal_top_3(scores::TScore) =
    partialsort(scores, 1:min(3, length(scores)); rev = true)
personal_top_3(::Any) = throw(ArgumentError("Expect a vector of non-negative integers"))
