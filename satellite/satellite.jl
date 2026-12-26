import Base: ==, convert, hash, isequal

"""
    Node{T}(v; l = nothing, r = nothing)

Immutable binary tree node storing value `v::T` and optional left (`l`) and
right (`r`) child nodes of type `Union{Nothing,Node{T}}`.
"""
struct Node{T}
    v::T
    l::Union{Nothing,Node{T}}
    r::Union{Nothing,Node{T}}

    Node{T}(v; l = nothing, r = nothing) where {T} = new(v, l, r)
end

_node_eltype(::Nothing) = Union{}
_node_eltype(::Node{T}) where {T} = T

"""
    Node(v; l = nothing, r = nothing)

Construct a `Node`, promoting the element type across `v` and any non-`nothing`
child subtrees `l` and `r`.
"""
function Node(v; l::Union{Nothing,Node} = nothing, r::Union{Nothing,Node} = nothing)
    T = promote_type(typeof(v), _node_eltype(l), _node_eltype(r))
    Node{T}(v; l, r)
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

"""
    tree_from_traversals(pre_o::AbstractVector, in_o::AbstractVector)

Reconstruct a binary tree (`Node{T}` or `nothing` if empty) from its pre-order
(`pre_o`) and in-order (`in_o`) traversals in ``O(n)`` time.

Throws `ArgumentError` if the traversals differ in length, contain repeated
items, or do not correspond to a valid binary tree.
"""
function tree_from_traversals(pre_o::AbstractVector, in_o::AbstractVector)
    length(pre_o) == length(in_o) ||
        throw(ArgumentError("preorder and inorder must have the same length"))
    isempty(pre_o) && return nothing
    allunique(pre_o) || throw(ArgumentError("repeated values detected in traversals"))

    T = promote_type(eltype(pre_o), eltype(in_o))
    in_index = Dict{eltype(in_o),Int}()
    sizehint!(in_index, length(in_o))
    for (ix, val) ∈ pairs(in_o)
        haskey(in_index, val) &&
            throw(ArgumentError("repeated values detected in traversals"))
        in_index[val] = ix
    end

    _build_tree(
        T,
        pre_o,
        in_index,
        firstindex(pre_o),
        lastindex(pre_o),
        firstindex(in_o),
        lastindex(in_o),
    )
end

function _build_tree(
    ::Type{T},
    pre_o::AbstractVector,
    in_index::Dict{K,Int},
    pre_lo::Int,
    pre_hi::Int,
    in_lo::Int,
    in_hi::Int,
) where {T,K}
    pre_lo > pre_hi && return nothing

    root = pre_o[pre_lo]
    rix = get(in_index, root, nothing)
    (isnothing(rix) || !(in_lo ≤ rix ≤ in_hi)) &&
        throw(ArgumentError("traversals must contain the same elements"))

    left_len = rix - in_lo
    lst = _build_tree(T, pre_o, in_index, pre_lo + 1, pre_lo + left_len, in_lo, rix - 1)
    rst = _build_tree(T, pre_o, in_index, pre_lo + left_len + 1, pre_hi, rix + 1, in_hi)
    Node{T}(convert(T, root); l = lst, r = rst)
end
