"""
    Queen(n::Integer)

Board state for the N-queens puzzle (backtracking solver), storing the column
of the queen placed in each row `1:n` in `vq`.

Reference: https://en.wikipedia.org/wiki/Eight_queens_puzzle
(e.g., 92 distinct solutions for `n = 8`, counting rotations/reflections).
"""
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
    free_pos(q::Queen, r::Integer, c::Integer) -> Bool

Check that position `(r, c)` is free by verifying no previously placed queen
in rows `1:(r - 1)` attacks it.
"""
function free_pos(q::Queen{T}, r::T, c::T)::Bool where {T<:Integer}
    for pr ∈ one(T):(r-one(T))
        pos_not_taken(r, c, pr, q.vq[pr]) || return false
    end
    true
end

"""
    queen_1sol(q::Queen; c=one(T)) -> Bool

Search for a single solution placing the first queen at row `1`, column `c`.
Stores the solution in `q.vq` when returning `true`.
"""
function queen_1sol(q::Queen{T}; c::T = one(T))::Bool where {T<:Integer}
    one(T) ≤ c ≤ q.n || throw(ArgumentError("Expecting 1 ≤ $(c) ≤ $(q.n)"))

    function _place_next_queen(r::T)::Bool
        r == q.n && return true
        nr = r + one(T)
        for col ∈ one(T):q.n
            if free_pos(q, nr, col)
                q.vq[nr] = col
                _place_next_queen(nr) && return true
            end
        end
        false
    end

    q.vq[1] = c
    _place_next_queen(one(T))
end

"""
    queen_sols(q::Queen; display=false) -> Int

Count all distinct N-queens solutions (including rotations and reflections).
When `display` is `true`, prints each board via `display_sol`.
"""
function queen_sols(q::Queen{T}; display::Bool = false)::Int where {T<:Integer}
    function _place_next_queen(r::T)::Int
        if r == q.n
            display && display_sol(q)
            return 1
        end
        nr = r + one(T)
        total = 0
        for col ∈ one(T):q.n
            if free_pos(q, nr, col)
                q.vq[nr] = col
                total += _place_next_queen(nr)
            end
        end
        total
    end

    _place_next_queen(zero(T))
end

"""
    display_sol(q::Queen, io::IO=stdout)

Print an ASCII board diagram for the current queen placement in `q.vq`.
"""
function display_sol(q::Queen, io::IO = stdout)
    border = "+" * "---+"^q.n
    println(io, border)
    for r ∈ 1:q.n
        col = q.vq[r]
        println(io, "|", "   |"^(col - 1), " Q |", "   |"^(q.n - col))
        println(io, border)
    end
end

"""
    pos_not_taken(r::Integer, c::Integer, pr::Integer, pc::Integer) -> Bool

Check that a queen at `(r, c)` does not conflict with a previously placed queen
at `(pr, pc)` where `pr < r` (same column: `c == pc`, same diagonal:
`|c - pc| == r - pr`).
"""
function pos_not_taken(r::Integer, c::Integer, pr::Integer, pc::Integer)::Bool
    pr < r || throw(
        ArgumentError("Expected row $(pr) to be (strictly) less than (possible) row: $(r)"),
    )
    pc ≠ c && abs(c - pc) ≠ r - pr
end
