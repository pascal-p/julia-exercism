import Base: show, ==

"""
    TreeNode(data; left=nothing, right=nothing)
    TreeNode(d::AbstractDict)

A binary tree node holding `data::T` with optional `parent`, `left`, and `right`
links.
"""
mutable struct TreeNode{T}
    data::T
    parent::Union{TreeNode{T},Nothing}
    left::Union{TreeNode{T},Nothing}
    right::Union{TreeNode{T},Nothing}

    function TreeNode{T}(
        data::T;
        parent::Union{TreeNode{T},Nothing} = nothing,
        left::Union{TreeNode{T},Nothing} = nothing,
        right::Union{TreeNode{T},Nothing} = nothing,
    ) where {T}
        new{T}(data, parent, left, right)
    end
end

TreeNode(
    value::T;
    left::Union{TreeNode{T},Nothing} = nothing,
    right::Union{TreeNode{T},Nothing} = nothing,
) where {T} = TreeNode{T}(value; parent = nothing, left, right)

TreeNode(d::AbstractDict) = _buildtree(d)

function Base.show(io::IO, tn::TreeNode)
    print(io, "TreeNode(data=$(tn.data), left=$(tn.left), right=$(tn.right))")
end

==(tn₁::TreeNode, tn₂::TreeNode) =
    tn₁.data == tn₂.data && tn₁.left == tn₂.left && tn₁.right == tn₂.right

"""
    Zipper{T}

A zipper over a binary tree of [`TreeNode{T}`](@ref), tracking the current
focus node (`tree`) and the root node (`root`) for [`reset!`](@ref).
"""
mutable struct Zipper{T}
    tree::Union{TreeNode{T},Nothing}
    root::Union{TreeNode{T},Nothing}
end

Zipper(tree::TreeNode{T}, root::TreeNode{T}) where {T} = Zipper{T}(tree, root)
Zipper(::Nothing, ::Nothing) = Zipper{Nothing}(nothing, nothing)

==(z₁::Zipper, z₂::Zipper) = z₁.tree == z₂.tree && z₁.root == z₂.root

## Public API

"""
    from_tree(tree)

Create a [`Zipper`](@ref) focused on the root of `tree` (a [`TreeNode`](@ref),
nested `AbstractDict` with `:value`/`:left`/`:right` keys, or `nothing`).
Deep-copies `tree` so mutations through the zipper do not alias the input.
"""
function from_tree(tn)
    t = _buildtree(tn)
    Zipper(t, t)
end

"""
    to_tree(zipper::Zipper)

Return the root [`TreeNode`](@ref) (or `nothing` if empty) of `zipper`.
"""
to_tree(zipper::Zipper) = zipper.root

"""
    to_dict(zipper::Zipper)

Convert the tree underlying `zipper` into a nested `Dict` with `:value`,
`:left`, and `:right` keys (or `nothing` if empty).
"""
to_dict(zipper::Zipper) = _to_dict(zipper.root)

"""
    value(zipper::Zipper)

Return the data stored at the current focus of `zipper`, or `nothing` if the
focus is empty.
"""
value(zipper::Zipper) = isnothing(zipper.tree) ? nothing : zipper.tree.data

"""
    left!(zipper::Zipper)

Move the focus of `zipper` to its left child. Returns `zipper` if a left child
exists, or `nothing` otherwise.
"""
function left!(zipper::Zipper)
    isnothing(zipper.tree) && return nothing
    zipper.tree = zipper.tree.left
    isnothing(zipper.tree) ? nothing : zipper
end

"""
    right!(zipper::Zipper)

Move the focus of `zipper` to its right child. Returns `zipper` if a right child
exists, or `nothing` otherwise.
"""
function right!(zipper::Zipper)
    isnothing(zipper.tree) && return nothing
    zipper.tree = zipper.tree.right
    isnothing(zipper.tree) ? nothing : zipper
end

"""
    up!(zipper::Zipper)

Move the focus of `zipper` to its parent node. Returns `zipper` if a parent
exists, or `nothing` otherwise.
"""
function up!(zipper::Zipper)
    isnothing(zipper.tree) && return nothing
    zipper.tree = zipper.tree.parent
    isnothing(zipper.tree) ? nothing : zipper
end

"""
    reset!(zipper::Zipper)

Reset the focus of `zipper` back to the root node and return `zipper`.
"""
reset!(zipper::Zipper) = (zipper.tree = zipper.root; zipper)

"""
    set_value(zipper::Zipper, val)

Set the data of the current focus node to `val` and return `zipper`.
Throws `ArgumentError` if the focus is empty or `val` has an incompatible type.
"""
function set_value(zipper::Zipper{T}, val) where {T}
    isnothing(zipper.tree) && throw(ArgumentError("Zipper focus is empty"))
    val isa T || throw(ArgumentError("Expected value of type $T, got $(typeof(val))"))
    zipper.tree.data = val
    zipper
end

"""
    set_left!(zipper::Zipper, subtree)

Replace the left child of the current focus node with `subtree` (a
[`TreeNode`](@ref), nested `AbstractDict`, or `nothing`) and return `zipper`.
Throws `ArgumentError` if the focus is empty.
"""
function set_left!(zipper::Zipper, tn)
    isnothing(zipper.tree) && throw(ArgumentError("Zipper focus is empty"))
    child = _buildtree(tn)
    !isnothing(child) && (child.parent = zipper.tree)
    zipper.tree.left = child
    zipper
end

"""
    set_right!(zipper::Zipper, subtree)

Replace the right child of the current focus node with `subtree` (a
[`TreeNode`](@ref), nested `AbstractDict`, or `nothing`) and return `zipper`.
Throws `ArgumentError` if the focus is empty.
"""
function set_right!(zipper::Zipper, tn)
    isnothing(zipper.tree) && throw(ArgumentError("Zipper focus is empty"))
    child = _buildtree(tn)
    !isnothing(child) && (child.parent = zipper.tree)
    zipper.tree.right = child
    zipper
end

## Internal Helpers

function _buildtree(d::AbstractDict)
    v = d[:value]
    ln = _buildtree(d[:left])
    rn = _buildtree(d[:right])
    cnode = TreeNode(v; left = ln, right = rn)
    !isnothing(cnode.left) && (cnode.left.parent = cnode)
    !isnothing(cnode.right) && (cnode.right.parent = cnode)
    cnode
end

function _buildtree(tn::TreeNode{T}) where {T}
    ln = _buildtree(tn.left)
    rn = _buildtree(tn.right)
    cnode = TreeNode{T}(tn.data; left = ln, right = rn)
    !isnothing(cnode.left) && (cnode.left.parent = cnode)
    !isnothing(cnode.right) && (cnode.right.parent = cnode)
    cnode
end

_buildtree(::Nothing) = nothing

_buildtree(x) = throw(ArgumentError("Unsupported tree representation: $(typeof(x))"))

function _to_dict(tn::TreeNode)
    Dict(:value => tn.data, :left => _to_dict(tn.left), :right => _to_dict(tn.right))
end

_to_dict(::Nothing) = nothing
