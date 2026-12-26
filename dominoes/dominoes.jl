const TT = UInt8
const Domino = Tuple{TT,TT}
const Dominoes = Vector{Domino}

function can_chain(dominoes::AbstractVector{<:Tuple{Integer,Integer}})
    ET = eltype(dominoes)
    if ET isa DataType && ET <: Tuple{Integer,Integer}
        T1, T2 = ET.parameters
        (T1 === Bool || T2 === Bool) &&
            throw(ArgumentError("Boolean domino values are not allowed."))
        T = promote_type(T1, T2)
    else
        any(d -> d[1] isa Bool || d[2] isa Bool, dominoes) &&
            throw(ArgumentError("Boolean domino values are not allowed."))
        T =
            isempty(dominoes) ? Int :
            mapreduce(d -> promote_type(typeof(d[1]), typeof(d[2])), promote_type, dominoes)
    end

    n = length(dominoes)
    n == 0 && return Tuple{T,T}[]

    if n == 1
        a, b = first(dominoes)
        return a == b ? Tuple{T,T}[(T(a), T(b))] : nothing
    end

    adj = Dict{T,Vector{Tuple{T,Int}}}()
    for (edge_id, (raw_a, raw_b)) ∈ enumerate(dominoes)
        a, b = T(raw_a), T(raw_b)
        push!(get!(Vector{Tuple{T,Int}}, adj, a), (b, edge_id))
        push!(get!(Vector{Tuple{T,Int}}, adj, b), (a, edge_id))
    end

    # An Eulerian circuit exists iff every vertex has even degree and all edges
    # lie in a single connected component.
    all(iseven ∘ length, values(adj)) || return nothing

    used = falses(n)
    stack = T[T(first(dominoes)[1])]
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

    length(circuit) == n + 1 || return nothing

    return Tuple{T,T}[(circuit[ix], circuit[ix+1]) for ix ∈ 1:n]
end

function can_chain(dominoes::AbstractVector{Any})
    isempty(dominoes) && return Tuple{Int,Int}[]
    all(d -> d isa Tuple{Integer,Integer}, dominoes) ||
        throw(ArgumentError("Expected a vector of integer 2-tuples."))
    any(d -> d[1] isa Bool || d[2] isa Bool, dominoes) &&
        throw(ArgumentError("Boolean domino values are not allowed."))
    T = mapreduce(d -> promote_type(typeof(d[1]), typeof(d[2])), promote_type, dominoes)
    can_chain(Tuple{T,T}[(T(d[1]), T(d[2])) for d ∈ dominoes])
end
