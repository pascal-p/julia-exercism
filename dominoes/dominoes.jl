const TT = UInt8

"""
    can_chain(dominoes::AbstractVector{Tuple{T1,T2}}) where {T1<:Integer,T2<:Integer}
    can_chain(dominoes::AbstractVector)

Return a valid closed domino chain using every stone in `dominoes` exactly once
(flipping stones as needed so adjacent halves match and the last half matches
the first), or `nothing` if no valid chain exists.

Uses Hierholzer's `O(V + E)` Eulerian circuit algorithm on the undirected
multigraph of domino halves. Throws `ArgumentError` if any value is a `Bool`
or any element is not an integer 2-tuple. Never mutates or aliases `dominoes`.
"""
function can_chain(dominoes::AbstractVector{Tuple{T1,T2}}) where {T1<:Integer,T2<:Integer}
    if isconcretetype(T1) && isconcretetype(T2)
        (T1 === Bool || T2 === Bool) &&
            throw(ArgumentError("Boolean domino values are not allowed."))
        return _can_chain(dominoes, promote_type(T1, T2))
    end
    _can_chain_untyped(dominoes)
end

can_chain(dominoes::AbstractVector) = _can_chain_untyped(dominoes)

function _can_chain_untyped(dominoes::AbstractVector)
    isempty(dominoes) && return Tuple{Int,Int}[]
    all(d -> d isa Tuple{Integer,Integer}, dominoes) ||
        throw(ArgumentError("Expected a vector of integer 2-tuples."))
    any(d -> d[1] isa Bool || d[2] isa Bool, dominoes) &&
        throw(ArgumentError("Boolean domino values are not allowed."))
    T = mapreduce(d -> promote_type(typeof(d[1]), typeof(d[2])), promote_type, dominoes)
    _can_chain(Tuple{T,T}[(T(d[1]), T(d[2])) for d ∈ dominoes], T)
end

function _can_chain(dominoes::AbstractVector, ::Type{T}) where {T<:Integer}
    n = length(dominoes)
    n == 0 && return Tuple{T,T}[]

    if n == 1
        a, b = first(dominoes)
        return a == b ? Tuple{T,T}[(T(a), T(b))] : nothing
    end

    adj = _build_adjacency(dominoes, T)
    # An Eulerian circuit exists ⟺ ∀v deg(v) is even and all edges lie in one component.
    all(iseven ∘ length, values(adj)) || return nothing

    circuit = _eulerian_circuit(adj, T(first(dominoes)[1]), n)
    length(circuit) == n + 1 || return nothing

    Tuple{T,T}[(circuit[ix], circuit[ix+1]) for ix ∈ 1:n]
end

function _build_adjacency(dominoes::AbstractVector, ::Type{T}) where {T<:Integer}
    adj = Dict{T,Vector{Tuple{T,Int}}}()
    for (edge_id, (raw_a, raw_b)) ∈ enumerate(dominoes)
        a, b = T(raw_a), T(raw_b)
        push!(get!(Vector{Tuple{T,Int}}, adj, a), (b, edge_id))
        push!(get!(Vector{Tuple{T,Int}}, adj, b), (a, edge_id))
    end
    adj
end

function _eulerian_circuit(
    adj::Dict{T,Vector{Tuple{T,Int}}},
    start::T,
    n::Int,
) where {T<:Integer}
    used = falses(n)
    stack = T[start]
    circuit = T[]
    sizehint!(circuit, n + 1)

    while !isempty(stack)
        v = stack[end]
        neighbors = adj[v]
        while !isempty(neighbors) && used[neighbors[end][2]]
            pop!(neighbors)
        end
        if !isempty(neighbors)
            u, edge_id = pop!(neighbors)
            used[edge_id] = true
            push!(stack, u)
        else
            push!(circuit, pop!(stack))
        end
    end

    circuit
end
