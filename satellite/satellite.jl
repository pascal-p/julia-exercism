import Base: ==, convert, hash, isequal

struct Node{T}
    v::T
    l::Union{Nothing,Node{T}}
    r::Union{Nothing,Node{T}}

    function Node{T}(v; l = nothing, r = nothing) where {T}
        new(v, l, r)
    end
end

_node_eltype(::Nothing) = Union{}
_node_eltype(::Node{T}) where {T} = T

function Node(v; l::Union{Nothing,Node} = nothing, r::Union{Nothing,Node} = nothing)
    T = promote_type(typeof(v), _node_eltype(l), _node_eltype(r))
    Node{T}(v; l = l, r = r)
end

convert(::Type{Node{T}}, n::Node{T}) where {T} = n
convert(::Type{Node{T}}, n::Node) where {T} = Node{T}(convert(T, n.v); l = n.l, r = n.r)

function ==(a::Node, b::Node)
    v_eq = a.v == b.v
    v_eq === false && return false
    l_eq = a.l == b.l
    l_eq === false && return false
    r_eq = a.r == b.r
    r_eq === false && return false
    v_eq & l_eq & r_eq
end

isequal(a::Node, b::Node) = isequal(a.v, b.v) && isequal(a.l, b.l) && isequal(a.r, b.r)
hash(n::Node, h::UInt) = hash(n.r, hash(n.l, hash(n.v, hash(:Node, h))))

function tree_from_traversals(pre_o::AbstractVector, in_o::AbstractVector)
    length(pre_o) == length(in_o) ||
        throw(ArgumentError("preorder and inorder should have the same length"))
    (has_duplicate(pre_o) || has_duplicate(in_o)) &&
        throw(ArgumentError("repeated values detected"))

    T = promote_type(eltype(pre_o), eltype(in_o))
    from_tree_trav_fn(T, pre_o, in_o)
end

function from_tree_trav_fn(::Type{T}, pre_o::AbstractVector, in_o::AbstractVector) where {T}
    n_pre = length(pre_o)
    n_pre == 0 && return nothing

    pre_first = firstindex(pre_o)
    in_first = firstindex(in_o)
    root = pre_o[pre_first]
    rix = findfirst(isequal(root), in_o)
    isnothing(rix) && throw(ArgumentError("Could not find the root in the in-order array"))

    left_len = rix - in_first
    lst = from_tree_trav_fn(
        T,
        @view(pre_o[(pre_first+1):(pre_first+left_len)]),
        @view(in_o[in_first:(rix-1)]),
    )
    rst = from_tree_trav_fn(
        T,
        @view(pre_o[(pre_first+left_len+1):lastindex(pre_o)]),
        @view(in_o[(rix+1):lastindex(in_o)]),
    )
    return Node{T}(convert(T, root); l = lst, r = rst)
end

function has_duplicate(v::AbstractVector)
    length(unique(v)) < length(v)
end
