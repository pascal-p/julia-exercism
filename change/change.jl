"""
    find_fewest_coins(coins::AbstractVector{<:Integer}, target::Integer)

Return a sorted `Vector` containing the fewest coins from `coins` whose values
sum to `target`.

Uses bottom-up dynamic programming (`O(target * length(coins))` time,
`O(target)` space) with parent-coin backtracking. Throws `ArgumentError` if
`target < 0`, any coin is non-positive, any argument is a `Bool`, or `target`
cannot be formed from `coins`.
"""
function find_fewest_coins(coins::AbstractVector{<:Integer}, target::Integer)
    (
        target isa Bool ||
        eltype(coins) === Bool ||
        (!isconcretetype(eltype(coins)) && any(c -> c isa Bool, coins))
    ) && throw(ArgumentError("Boolean arguments are not allowed."))
    target < 0 && throw(ArgumentError("Negative totals are not allowed."))
    any(≤(0), coins) && throw(ArgumentError("Coin values must be strictly positive."))

    R =
        isconcretetype(eltype(coins)) ? promote_type(eltype(coins), typeof(target)) :
        typeof(target)
    target == 0 && return R[]

    valid_coins = sort!(unique!([R(c) for c ∈ coins if c ≤ target]))
    isempty(valid_coins) && throw(
        ArgumentError("The total $(target) cannot be represented in the given currency."),
    )

    target_int = Int(target)
    min_coins, last_coin = _solve_dp(valid_coins, target_int)
    count = min_coins[target_int+1]
    count == typemax(Int) && throw(
        ArgumentError("The total $(target) cannot be represented in the given currency."),
    )

    _reconstruct_coins(last_coin, target_int, count)
end

function _solve_dp(coins::Vector{R}, target::Int) where {R<:Integer}
    min_coins = fill(typemax(Int), target + 1)
    last_coin = zeros(R, target + 1)
    min_coins[1] = 0

    # Iterating sorted coins ascending with strict `<` guarantees `last_coin[ix]`
    # is the smallest coin in an optimal solution for amount `ix - 1`, so
    # backtracking yields coins in non-decreasing order without re-sorting.
    for amt ∈ 1:target
        best = typemax(Int)
        chosen = zero(R)
        for c ∈ coins
            ci = Int(c)
            ci > amt && break
            prev = min_coins[amt-ci+1]
            if prev ≠ typemax(Int) && prev + 1 < best
                best = prev + 1
                chosen = c
            end
        end
        if best ≠ typemax(Int)
            min_coins[amt+1] = best
            last_coin[amt+1] = chosen
        end
    end

    (min_coins, last_coin)
end

function _reconstruct_coins(
    last_coin::Vector{R},
    target::Int,
    count::Int,
) where {R<:Integer}
    result = Vector{R}(undef, count)
    rem = target
    for ix ∈ 1:count
        c = last_coin[rem+1]
        result[ix] = c
        rem -= Int(c)
    end
    result
end
