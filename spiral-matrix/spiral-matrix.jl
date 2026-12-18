const DT = Matrix{Int}

abstract type Strategy end

struct ImperativeStrategy <: Strategy end
struct FunctionalStrategy <: Strategy end

const DEFAULT_STRATEGY = FunctionalStrategy()

"""
    spiral_matrix(n::Integer) -> Matrix{Int}

Return an `n × n` matrix filled with `1:n^2` in an inward, clockwise spiral order
starting from the top-left corner. Returns an empty `0 × 0` `Matrix{Int}` for `n == 0`
and throws `ArgumentError` for negative or non-integer inputs.

# Examples
```text
Spiral matrix of size 3:
1 2 3
8 9 4
7 6 5

Spiral matrix of size 4:
 1  2  3 4
12 13 14 5
11 16 15 6
10  9  8 7
```
"""
function spiral_matrix(n::T; strategy::Strategy = DEFAULT_STRATEGY)::DT where {T<:Unsigned}
    n == zero(T) && return DT(undef, 0, 0)
    n == one(T) && return ones(eltype(DT), 1, 1)
    spiral_matrix(n, strategy)
end

function spiral_matrix(n::T, ::ImperativeStrategy)::DT where {T<:Unsigned}
    mx = DT(undef, n, n)
    k, u, v = 0, 1, Int(n)
    while u ≤ v
        (_, _, _, k) =
            (mx, u, v, k) |>
            top_left_right! |>
            right_top_down! |>
            bottom_right_left! |>
            left_bottom_up!

        u += 1
        v -= 1
    end

    mx
end

function spiral_matrix(n::T, ::FunctionalStrategy)::DT where {T<:Unsigned}
    mx = DT(undef, n, n)
    k, u, v = 0, 1, Int(n)
    while u ≤ v
        (_, _, _, k) = foldl(|>, EDGE_FILLERS; init = (mx, u, v, k))
        u += 1
        v -= 1
    end

    mx
end

function spiral_matrix(n::T; strategy::Strategy = DEFAULT_STRATEGY)::DT where {T<:Integer}
    n < 0 && throw(ArgumentError("Expecting a positive Integer as argument!"))
    spiral_matrix(UInt(n))
end

# Bool can be converted to Int
spiral_matrix(n::Bool; strategy::Strategy = DEFAULT_STRATEGY) = UInt(n) |> spiral_matrix

spiral_matrix(_::Any; strategy::Strategy = DEFAULT_STRATEGY) =
    throw(ArgumentError("Expecting a positive Integer as argument!"))

@inline function top_left_right!((mx, u, v, k)::Tuple{DT,Int,Int,Int})
    # top horizontal(keeping row constant): left -> right
    for c ∈ u:v
        mx[u, c] = (k += 1)
    end
    (mx, u, v, k)
end

@inline function bottom_right_left!((mx, u, v, k)::Tuple{DT,Int,Int,Int})
    # bottom horizontal (keeping row constant): right -> left
    for c ∈ (v-1):-1:u
        mx[v, c] = (k += 1)
    end
    (mx, u, v, k)
end

@inline function right_top_down!((mx, u, v, k)::Tuple{DT,Int,Int,Int})
    # right vertical (keeping column constant): top -> down
    for r ∈ (u+1):v
        mx[r, v] = (k += 1)
    end
    (mx, u, v, k)
end

@inline function left_bottom_up!((mx, u, v, k)::Tuple{DT,Int,Int,Int})
    # left vertical (keeping column constant): bottom -> up
    for r ∈ (v-1):-1:(u+1)
        mx[r, u] = (k += 1)
    end
    (mx, u, v, k)
end

const EDGE_FILLERS = (top_left_right!, right_top_down!, bottom_right_left!, left_bottom_up!)
