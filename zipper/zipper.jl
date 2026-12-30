"""
Creating a zipper for a binary tree.

Zippers are a purely functional way of navigating within a data structure and manipulating it.
They essentially contain a data structure and a pointer into that data structure (called the focus).
"""

import Base: show
import Base: ==

## ====================================================================

mutable struct TreeNode{T<:Any}
    data::T
    parent::Union{TreeNode,Nothing}
    left::Union{TreeNode,Nothing}
    right::Union{TreeNode,Nothing}

    function TreeNode{T}(
        data::T;
        parent = nothing,
        left = nothing,
        right = nothing,
    ) where {T<:Any}
        new(data, parent, left, right)
    end
end

const TN = Union{TreeNode,Nothing}

TreeNode(value::T) where {T<:Any} = TreeNode{T}(value)
TreeNode(value::T; left::TN = nothing, right::TN = nothing) where {T<:Any} =
    TreeNode{T}(value; parent = nothing, left, right)

TreeNode(d::Dict) = _buildtree(d)

set_value(tn::TreeNode{T}, value::T) where {T<:Any} = (tn.data = value; tn)

function Base.show(io::IO, tn::TreeNode{T}) where {T<:Any}
    print(io, "TreeNode(data=$(tn.data), left=$(tn.left), right=$(tn.right))")
end

==(tn₁::TreeNode, tn₂::TreeNode) =
    tn₁.data == tn₂.data && tn₁.left == tn₂.left && tn₁.right == tn₂.right

## ====================================================================

mutable struct Zipper
    tree::TN
    root::TN # for reset!
end

==(z₁::Zipper, z₂::Zipper) = z₁.tree == z₂.tree && z₁.root == z₂.root

## Public API
function from_tree(tn)::Zipper
    t = _buildtree(tn)
    Zipper(t, t)
end

to_tree(zipper::Zipper) = zipper.root

to_dict(zipper::Zipper) = _to_dict(zipper.root)

value(zipper::Zipper) = zipper.tree !== nothing ? zipper.tree.data : nothing

function left!(zipper::Zipper)
    isnothing(zipper.tree) && return nothing
    zipper.tree = zipper.tree.left
    isnothing(zipper.tree) ? nothing : zipper
end

function right!(zipper::Zipper)
    isnothing(zipper.tree) && return nothing
    zipper.tree = zipper.tree.right
    isnothing(zipper.tree) ? nothing : zipper
end

function set_value(zipper::Zipper, value::T) where {T<:Any}
    isnothing(zipper.tree) && throw(ArgumentError("Zipper focus is empty"))
    typeof(value) == typeof(zipper.tree.data) || throw(
        ArgumentError(
            "Expected value of type $(typeof(zipper.tree.data)), got $(typeof(value))",
        ),
    )
    zipper.tree.data = value
    zipper
end

function set_left!(zipper::Zipper, tn::TN)
    isnothing(zipper.tree) && throw(ArgumentError("Zipper focus is empty"))
    child = isnothing(tn) ? nothing : _buildtree(tn)
    !isnothing(child) && (child.parent = zipper.tree)
    zipper.tree.left = child
    zipper
end

function set_right!(zipper::Zipper, tn::TN)
    isnothing(zipper.tree) && throw(ArgumentError("Zipper focus is empty"))
    child = isnothing(tn) ? nothing : _buildtree(tn)
    !isnothing(child) && (child.parent = zipper.tree)
    zipper.tree.right = child
    zipper
end

function up!(zipper::Zipper)
    isnothing(zipper.tree) && return nothing
    zipper.tree = zipper.tree.parent
    isnothing(zipper.tree) ? nothing : zipper
end

reset!(zipper::Zipper) = (zipper.tree = zipper.root; zipper)


## Internal

function _buildtree(tn::Dict)
    while tn !== nothing
        v = tn[:value]
        ln = _buildtree(tn[:left])
        rn = _buildtree(tn[:right])

        cnode = TreeNode(v; left = ln, right = rn)

        cnode.left !== nothing && (cnode.left.parent = cnode)
        cnode.right !== nothing && (cnode.right.parent = cnode)

        return cnode
    end
end

function _buildtree(tn::TreeNode)
    ln = _buildtree(tn.left)
    rn = _buildtree(tn.right)
    cnode = TreeNode(tn.data; left = ln, right = rn)
    !isnothing(cnode.left) && (cnode.left.parent = cnode)
    !isnothing(cnode.right) && (cnode.right.parent = cnode)
    cnode
end

_buildtree(::Nothing) = nothing

_buildtree(Any) = throw(ArgumentError("Cannot deal with this type"))

function _to_dict(tn::TN)::Union{Dict,Nothing}
    while tn !== nothing
        v = tn.data
        ln = _to_dict(tn.left)
        rn = _to_dict(tn.right)
        return Dict(:value => v, :left => ln, :right => rn)
    end
end
