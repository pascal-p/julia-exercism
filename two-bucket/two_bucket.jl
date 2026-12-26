"""
    measure(b1::Integer, b2::Integer, goal::Integer, start::Symbol)

Solve the Two Bucket water-pouring puzzle for bucket capacities `b1` (`:one`)
and `b2` (`:two`), target volume `goal`, and initial bucket to fill `start`
(`:one` or `:two`).

Returns `(moves, goal_bucket, other_bucket)` giving the minimum number of
actions (fill, empty, or transfer), which bucket holds `goal` (`:one` or
`:two`), and the liters remaining in the other bucket. Never visits the
forbidden opposite starting state (starting bucket empty and other bucket full).

Throws `ArgumentError` if inputs are `Bool`, capacities are non-positive,
`start ∉ (:one, :two)`, `goal ∉ 1:max(b1, b2)`, or `goal` is not a multiple of
`gcd(b1, b2)`.
"""
function measure(b1::Integer, b2::Integer, goal::Integer, start::Symbol)
    (b1 isa Bool || b2 isa Bool || goal isa Bool) &&
        throw(ArgumentError("bucket capacities and goal must not be Bool"))
    start ∈ (:one, :two) ||
        throw(ArgumentError("start bucket must be :one or :two, got :$start"))
    (b1 > 0 && b2 > 0) ||
        throw(ArgumentError("bucket capacities must be positive, got ($b1, $b2)"))
    1 ≤ goal ≤ max(b1, b2) ||
        throw(ArgumentError("goal must satisfy 1 ≤ goal ≤ max(b1, b2), got $goal"))
    goal % gcd(b1, b2) == 0 ||
        throw(ArgumentError("goal $goal cannot be achieved with buckets ($b1, $b2)"))

    T = promote_type(typeof(b1), typeof(b2), typeof(goal))
    _pour_steps(T(b1), T(b2), T(goal), start)
end

# Move 1 must fill the starting bucket (`src`). Because the opposite starting
# state `(0, dst_cap)` is forbidden, the state graph has only two shortest-path
# branches: filling `dst` on move 2 (optimal iff `goal == dst_cap`), or the
# deterministic forward pouring cycle `fill src → pour src → dst → empty dst`.
function _pour_steps(b1::T, b2::T, goal::T, start::Symbol) where {T<:Integer}
    M = promote_type(Int, T)
    src_cap, dst_cap = start === :one ? (b1, b2) : (b2, b1)
    src_sym, dst_sym = start === :one ? (:one, :two) : (:two, :one)

    goal == src_cap && return (one(M), src_sym, zero(T))
    goal == dst_cap && return (M(2), dst_sym, src_cap)

    src, dst, moves = src_cap, zero(T), one(M)
    while src ≠ goal && dst ≠ goal
        if src == zero(T)
            src = src_cap
        elseif dst == dst_cap
            dst = zero(T)
        else
            pour = min(src, dst_cap - dst)
            src -= pour
            dst += pour
        end
        moves += one(M)
    end

    src == goal ? (moves, src_sym, dst) : (moves, dst_sym, src)
end
