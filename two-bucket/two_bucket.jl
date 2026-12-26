# Two Bucket problem
#
# Given two buckets of positive integer capacities and a target goal volume,
# determine the minimum number of moves (fill, empty, transfer) to measure the
# goal in a single bucket, starting by filling either bucket `:one` or `:two`,
# without ever reaching the opposite starting state (starting bucket empty and
# other bucket full).

struct Bucket{T<:Integer}
    content::Vector{T}
    cap::Vector{T}

    function Bucket{T}(cap::T) where {T<:Integer}
        cap > 0 || throw(ArgumentError("Expecting capacity to be greater than 0"))
        new{T}([zero(T)], [cap])
    end
end

Bucket(cap::T) where {T<:Integer} = Bucket{T}(cap)

capacity(b::Bucket) = b.cap[1]
content(b::Bucket) = b.content[1]
is_full(b::Bucket) = b.content[1] == b.cap[1]
is_empty(b::Bucket) = b.content[1] == 0

function filling!(b::Bucket)
    b.content[1] = b.cap[1]
    b
end

function emptying!(b::Bucket{T}) where {T}
    b.content[1] = zero(T)
    b
end

function transfer!(bsrc::Bucket, bdst::Bucket)
    t_units = min(capacity(bdst) - content(bdst), content(bsrc))
    bdst.content[1] += t_units
    bsrc.content[1] -= t_units
    (bsrc, bdst)
end

struct Problem{T<:Integer,M<:Integer}
    b1::Bucket{T}
    b2::Bucket{T}
    goal::T
    move::Vector{M}

    function Problem(b1::Bucket{T}, b2::Bucket{T}, goal::T) where {T<:Integer}
        1 ≤ goal ≤ max(capacity(b1), capacity(b2)) ||
            throw(ArgumentError("goal must satisfy 1 ≤ goal ≤ max(b1, b2)"))
        M = promote_type(Int, T)
        new{T,M}(b1, b2, goal, [zero(M)])
    end
end

function solve(pb::Problem{T,M}, start::Symbol) where {T,M}
    start ∈ (:one, :two) || throw(ArgumentError("$(start) should be either :one or :two"))

    b1, b2 = pb.b1, pb.b2
    g = gcd(capacity(b1), capacity(b2))
    pb.goal % g == 0 || throw(ArgumentError("goal $(pb.goal) cannot be achieved"))

    src, dst = start === :one ? (b1, b2) : (b2, b1)
    src_sym, dst_sym = start === :one ? (:one, :two) : (:two, :one)

    pb.goal == capacity(src) && return (one(M), src_sym, zero(T))
    pb.goal == capacity(dst) && return (M(2), dst_sym, capacity(src))

    strategy(pb, dst)
end

function strategy(pb::Problem, b::Bucket)
    o_b = b === pb.b1 ? pb.b2 : pb.b1

    filling!(o_b)
    pb.move[1] += 1
    while !goal_reached(pb)
        if is_empty(o_b)
            filling!(o_b)
        elseif is_full(b)
            emptying!(b)
        else
            transfer!(o_b, b)
        end
        pb.move[1] += 1
    end

    solution(pb)
end

function goal_reached(pb::Problem)
    content(pb.b1) == pb.goal || content(pb.b2) == pb.goal
end

function solution(pb::Problem)
    content(pb.b1) == pb.goal ? (pb.move[1], :one, content(pb.b2)) :
    (pb.move[1], :two, content(pb.b1))
end

function measure(b1::Integer, b2::Integer, goal::Integer, start::Symbol)
    (b1 isa Bool || b2 isa Bool || goal isa Bool) &&
        throw(ArgumentError("bucket capacities and goal must not be Bool"))
    start ∈ (:one, :two) || throw(ArgumentError("$(start) should be either :one or :two"))
    (b1 > 0 && b2 > 0) || throw(ArgumentError("bucket capacities must be positive"))
    1 ≤ goal ≤ max(b1, b2) || throw(ArgumentError("goal must be between 1 and max(b1, b2)"))

    T = promote_type(typeof(b1), typeof(b2), typeof(goal))
    pb = Problem(Bucket(T(b1)), Bucket(T(b2)), T(goal))
    solve(pb, start)
end
