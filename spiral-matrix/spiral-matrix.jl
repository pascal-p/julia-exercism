const DT = Matrix{Int}

"""
  Given the size, return a square matrix of numbers in spiral order.

  The matrix should be filled with natural numbers, starting from 1 in the top-left corner, increasing in an inward,
clockwise spiral order, like these examples:

Spiral matrix of size 3:
1 2 3
8 9 4
7 6 5

Spiral matrix of size 4:
 1  2  3 4
12 13 14 5
11 16 15 6
10  9  8 7
"""
function spiral_matrix(n::T)::DT where {T<:Unsigned}
    n == zero(T) && return DT(undef, 0, 0)
    n == one(T) && return ones(eltype(DT), 1, 1)

    mx = DT(undef, n, n)
    k, u, v = 0, 1, Int(n)
    while u ≤ v
        for c ∈ u:v
            mx[u, c] = (k += 1)  # top horizontal(keeping row constant): left -> right
        end

        for r ∈ (u+1):v
            mx[r, v] = (k += 1)  # right vertical (keeping column constant): top -> down
        end

        for c ∈ (v-1):-1:u
            mx[v, c] = (k += 1)  # bottom horizontal (keeping row constant): right -> left
        end

        for r ∈ (v-1):-1:(u+1)
            mx[r, u] = (k += 1)  # left vertical (keeping column constant): bottom -> up
        end

        u += 1
        v -= 1
    end

    mx
end

function spiral_matrix(n::T)::DT where {T<:Integer}
    n < 0 && throw(ArgumentError("Expecting a positive Integer as argument!"))
    spiral_matrix(UInt(n))
end

# Bool can be converted to Int
spiral_matrix(n::Bool) = UInt(n) |> spiral_matrix

spiral_matrix(_::Any) = throw(ArgumentError("Expecting a positive Integer as argument!"))
