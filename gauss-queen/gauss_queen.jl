"""
  Eight queens puzzle (using backtracking)

  cf. https://en.wikipedia.org/wiki/Eight_queens_puzzle

  The eight queens puzzle has 92 distinct solutions.
  If solutions that differ only by the symmetry operations of rotation and reflection of the board are counted as one,
  the puzzle has 12 solutiones. These are called fundamental solutions; representatives of each are shown below.

  This implementation list all the solutions (regardless of rotations/symetries ...)
  ex. 92 solutions (for 8 queens) and so on...
"""

const DT = Int32

struct Queen{T<:Integer}
    n::T
    vq::Vector{T}

    function Queen(n::T) where {T<:Integer}
        n isa Bool && throw(ArgumentError("Expecting a non-boolean integer"))
        n > zero(T) || throw(ArgumentError("Expecting n to be strictly positive"))

        new{T}(n, Vector{T}(undef, n))
    end
end


"""
Check that position (r, c) is available (free) by comparing with positions already taken
"""
function free_pos(q::Queen{T}, r::T, c::T)::Bool where {T<:Integer}
    free = true

    for pr ∈ one(T):(r-one(T))
        free = pos_not_taken(r, c, pr, q.vq[pr])
        !free && break
    end

    free
end


"""
  Try 1 solution, given a column c (thus taking initial position at (r=1, c)

"""
function queen_1sol(q::Queen{T}; c::T = one(T))::Bool where {T<:Integer}
    one(T) ≤ c ≤ q.n || throw(ArgumentError("Expecting 1 ≤ $(c) ≤ $(q.n)"))

    function _place_next_queen(r::T)::Bool
        r == q.n && return true

        poss = false

        for col ∈ one(T):q.n
            nr = r + one(T)

            if free_pos(q, nr, col)
                q.vq[nr] = col
                poss = _place_next_queen(nr)
            end

            poss && break
        end

        poss
    end

    q.vq[1] = c
    _place_next_queen(one(T))
end


"""
  All solutions
"""
function queen_sols(q::Queen{T}; display = false) where {T<:Integer}
    function _place_next_queen(r::T)::Int
        if r == q.n
            display && display_sol(q)
            return 1
        end

        total = 0
        for col ∈ one(T):q.n
            if free_pos(q, r + one(T), col)
                q.vq[r+one(T)] = col
                total += _place_next_queen(r + one(T))
            end
        end
        total
    end

    _place_next_queen(zero(T))
end


function display_sol(q::Queen)
    str = string("+", "---+" ^ q.n, "\n")

    for r = 1:q.n
        str =
            string(str, "|", "   |" ^ (q.vq[r] - 1), " Q |", "   |" ^ (q.n - q.vq[r]), "\n")
        str = string(str, "+", "---+" ^ q.n, "\n")
    end

    println(str)
end


"""
Check that a given queen at possible position(pr, pc) is not in conflict with another one
at position (r, c)

meaning these queens are NOT:
- on the same row      → trivially ensure by making pr < r
- on the same column   → check than c ≠ pc
- on the same diagonal → |c - pc| ≠ r - pr

(pr , pc) ≡ already (previously) taken row and col
"""
function pos_not_taken(r::Integer, c::Integer, pr::Integer, pc::Integer)::Bool
    pr < r || throw(
        ArgumentError("Expected row $(pr) to be (strictly) less than (possible) row: $(r)"),
    )

    pc ≠ c && abs(c - pc) ≠ r - pr
end
