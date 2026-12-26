const T = Int
const VT = AbstractVector{T}
const VTV = Vector{Tuple{T,VT}}

function find_fewest_coins(coins::AbstractVector{<:Integer}, target::Integer)
    """
      Correctly determine the fewest number of coins to be given to a customer such
      that the sum of the coins' value would equal the correct amount of change.

      Using DP technique.
      res_ary is an array of array: [number of coins, [array of change]]
    """
    (target isa Bool || eltype(coins) === Bool || any(c -> c isa Bool, coins)) &&
        throw(ArgumentError("Boolean arguments are not allowed."))
    target < 0 && throw(ArgumentError("Negative totals are not allowed."))
    any(≤(0), coins) && throw(ArgumentError("Coin values must be strictly positive."))

    R = promote_type(eltype(coins), typeof(target))
    target == 0 && return R[]

    valid_coins = sort!(unique!([R(c) for c ∈ coins if c ≤ target]))
    isempty(valid_coins) && throw(
        ArgumentError("The total $(target) cannot be represented in the given currency."),
    )

    target_int = Int(target)
    res_ary = solve(valid_coins, target_int, alloc_array)

    (res_ary[target_int+1][1] == typemax(Int)) && throw(
        ArgumentError("The total $(target) cannot be represented in the given currency."),
    )

    res_ary[target_int+1][2][1:(end-1)]
end

function find_fewest_coins₂(coins::VT, target::T)::VT
    """
      Correctly determine the fewest number of coins to be given to a customer such
      that the sum of the coins' value would equal the correct amount of change.

      Using DP technique.
      res_ary is an array of array: [number of coins, [array of change]]
    """
    target < 0 && throw(ArgumentError("Negative totals are not allowed."))
    target == 0 && (return [])
    res_ary = solve(coins, target, alloc_array₂)

    (length(res_ary[target+1][2]) == 0 || sum(res_ary[target+1][2]) != target) && throw(
        ArgumentError("The total $(target) cannot be represented in the given currency."),
    )

    res_ary[target+1][2]
end

@inline function solve(coins::AbstractVector{R}, target::Int, fn) where {R<:Integer}
    res_ary = fn(R, target)
    for t ∈ 2:(target+1)
        for c ∈ coins
            ci = Int(c)
            t - ci > 0 || break
            (n, ch) = res_ary[t-ci]
            n != typemax(Int) &&
                (n + 1) < res_ary[t][1] &&
                (res_ary[t] = (n + 1, [c, ch...]))
        end
    end
    res_ary
end

function alloc_array(::Type{R}, target::Int) where {R<:Integer}
    ary = Vector{Tuple{Int,Vector{R}}}(undef, target + 1)
    for t = 2:(target+1)
        ary[t] = (typemax(Int), [zero(R)])
    end
    ary[1] = (0, [zero(R)])
    ary
end

function alloc_array₂(target::Int)::Vector{Tuple{Int,Vector{Int}}}
    ary = [(typemax(Int), []) for _ = 1:(target+1)]
    ary[1] = (0, [])
    ary
end


#
# include("solver.jl")
# a, b = 3, 5
# S, M, L = (Bucket(:small, a, a), Bucket(:medium, b, b), Bucket(:large, a + b, 0))
# solver(S,  M, L)

# Any[
#   Any[4, [(3, 5, 0), (0, 5, 3), (3, 2, 3), (0, 2, 6), (2, 0, 6), (0, 0, 8)]],
#   Any[5, [(3, 5, 0), (0, 5, 3), (3, 2, 3), (0, 2, 6), (2, 0, 6), (3, 0, 5), (0, 3, 5), (0, 0, 8)]],

#   Any[5, [(3, 5, 0), (0, 5, 3), (3, 2, 3), (0, 2, 6), (2, 0, 6), (3, 0, 5), (0, 3, 5), (3, 3, 2), (1, 5, 2)]],
#   Any[4, [(3, 5, 0), (0, 5, 3), (3, 2, 3), (0, 2, 6), (2, 0, 6), (3, 0, 5), (0, 3, 5), (3, 3, 2), (1, 5, 2)]],

#   Any[4, [(3, 5, 0), (0, 5, 3), (3, 2, 3), (0, 2, 6), (2, 0, 6), (3, 0, 5), (0, 3, 5), (0, 0, 8)]],
#   Any[3, [(3, 5, 0), (0, 5, 3), (3, 2, 3), (0, 2, 6), (2, 0, 6), (3, 0, 5), (0, 3, 5), (0, 0, 8)]],
#   Any[3, [(3, 5, 0), (0, 5, 3), (3, 2, 3), (0, 2, 6), (2, 0, 6), (0, 0, 8)]],
#   Any[2, [(3, 5, 0), (0, 5, 3), (3, 2, 3), (0, 2, 6), (2, 0, 6), (0, 0, 8)]],
#   Any[1, [(3, 5, 0), (0, 5, 3), (3, 2, 3), (0, 2, 6), (2, 0, 6), (0, 0, 8)]],
#   Any[0, [(3, 5, 0), (0, 5, 3), (3, 2, 3), (0, 2, 6), (2, 0, 6), (0, 0, 8)]]
# ]


# Any[
#     Any[4, [(3, 5, 0), (0, 5, 3), (3, 2, 3), (0, 2, 6), (2, 0, 6), (0, 0, 8)]],
#     Any[3, [(3, 5, 0), (0, 5, 3), (3, 2, 3), (0, 2, 6), (2, 0, 6), (0, 0, 8)]],
#     Any[2, [(3, 5, 0), (3, 0, 5), (0, 3, 5), (0, 0, 8)]],
#     Any[1, [(3, 5, 0), (3, 0, 5), (0, 3, 5), (0, 0, 8)]],
#     Any[2, [(3, 5, 0), (0, 5, 3), (3, 2, 3), (0, 2, 6)]],
#     Any[0, [(3, 5, 0), (3, 0, 5)]],
#     Any[1, [(3, 5, 0), (0, 5, 3), (3, 2, 3), (0, 2, 6)]],
#     Any[0, [(3, 5, 0), (3, 0, 5)]],
#     Any[0, [(3, 5, 0), (0, 5, 3), (3, 2, 3), (0, 2, 6)]],
#     Any[0, [(3, 5, 0), (3, 0, 5), (0, 3, 5), (0, 0, 8)]],
#     Any[2, [(3, 5, 0), (0, 5, 3), (3, 2, 3), (0, 2, 6), (2, 0, 6), (0, 0, 8)]],
#     Any[0, [(3, 5, 0), (3, 0, 5)]],
#     Any[1, [(3, 5, 0), (0, 5, 3), (3, 2, 3), (0, 2, 6), (2, 0, 6), (0, 0, 8)]],
#     Any[0, [(3, 5, 0), (3, 0, 5)]],
#     Any[0, [(3, 5, 0), (0, 5, 3), (3, 2, 3), (0, 2, 6), (2, 0, 6), (0, 0, 8)]],
#     Any[0, [(3, 5, 0), (3, 0, 5)]]
# ]
