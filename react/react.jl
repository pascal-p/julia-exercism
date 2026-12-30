import Base: setproperty!

"""
    Cell{T}

Abstract supertype for reactive cells holding a value of type `T`.
"""
abstract type Cell{T} end

"""
    InputCell{T}(value)
    InputCell(value)

A reactive input cell whose `value` can be updated via `cell.value = new_val`,
triggering topological propagation to all dependent `ComputeCell`s.
"""
mutable struct InputCell{T} <: Cell{T}
    value::T
    observers::Set{Cell{T}}

    InputCell{T}(value) where {T} = new{T}(convert(T, value), Set{Cell{T}}())
end
InputCell(value::T) where {T} = InputCell{T}(value)

"""
    ComputeCell{T}(inputs, fn)
    ComputeCell(inputs, fn)

A reactive cell whose value is computed from `inputs` via `fn(values)` and kept
in sync whenever any upstream `InputCell` changes.
"""
mutable struct ComputeCell{T} <: Cell{T}
    inputs::Vector{Cell{T}}
    fn::Function
    value::T
    observers::Set{Cell{T}}
    callbacks::Set{Function}

    function ComputeCell{T}(inputs::AbstractVector{<:Cell{T}}, fn::Function) where {T}
        cells = collect(Cell{T}, inputs)
        observers = Set{Cell{T}}()
        callbacks = Set{Function}()
        value = convert(T, _calc(fn, cells))
        cc = new{T}(cells, fn, value, observers, callbacks)
        for inp ∈ cells
            push!(inp.observers, cc)
        end
        cc
    end
end
ComputeCell(inputs::AbstractVector{<:Cell{T}}, fn::Function) where {T} =
    ComputeCell{T}(inputs, fn)

_calc(fn::Function, inputs::Vector{Cell{T}}) where {T} = fn(T[x.value for x ∈ inputs])

"""
    propagate(ic::InputCell)

Recompute all `ComputeCell`s reachable from `ic` in topological order (preventing
glitches in diamond dependency graphs), then invoke callbacks for every cell
whose final stable value changed.
"""
function propagate(ic::InputCell{T}) where {T}
    isempty(ic.observers) && return nothing

    # Collect all reachable ComputeCells
    reachable = Set{ComputeCell{T}}()
    stack = ComputeCell{T}[]
    for obs ∈ ic.observers
        obs isa ComputeCell{T} && push!(stack, obs)
    end
    while !isempty(stack)
        cell = pop!(stack)
        cell ∈ reachable && continue
        push!(reachable, cell)
        for obs ∈ cell.observers
            obs isa ComputeCell{T} && obs ∉ reachable && push!(stack, obs)
        end
    end

    # Compute in-degrees within the reachable subgraph (Kahn's algorithm)
    indeg = Dict{ComputeCell{T},Int}(cell => 0 for cell ∈ reachable)
    for cell ∈ reachable
        for obs ∈ cell.observers
            obs isa ComputeCell{T} && haskey(indeg, obs) && (indeg[obs] += 1)
        end
    end

    # Evaluate in topological order so every cell sees consistent upstream values
    queue = ComputeCell{T}[cell for (cell, deg) ∈ indeg if deg == 0]
    changed = ComputeCell{T}[]
    while !isempty(queue)
        cell = popfirst!(queue)
        old_val = cell.value
        calc(cell)
        cell.value ≠ old_val && push!(changed, cell)
        for obs ∈ cell.observers
            if obs isa ComputeCell{T} && haskey(indeg, obs)
                indeg[obs] -= 1
                indeg[obs] == 0 && push!(queue, obs)
            end
        end
    end

    # Fire callbacks only after the entire graph has reached a new stable state
    for cell ∈ changed
        invoke_callbacks(cell)
    end
    nothing
end

function setproperty!(ic::InputCell{T}, symb::Symbol, val) where {T}
    symb === :value || throw(KeyError("attribute $(symb) not supported"))
    new_val = convert(T, val)
    old_val = ic.value
    setfield!(ic, :value, new_val)
    old_val ≠ new_val && propagate(ic)
    new_val
end

"""
    add_callback(cc::ComputeCell, cb::Function)

Register callback `cb(new_value)` to be invoked whenever `cc.value` changes in a
new stable state.
"""
add_callback(cc::ComputeCell, cb::Function) = push!(cc.callbacks, cb)

"""
    remove_callback(cc::ComputeCell, cb::Function)

Unregister callback `cb` from `cc`. Removing an unregistered callback is a no-op.
"""
remove_callback(cc::ComputeCell, cb::Function) = delete!(cc.callbacks, cb)

function invoke_callbacks(cc::ComputeCell)
    for cb ∈ copy(cc.callbacks)
        cb(cc.value)
    end
end

calc(cc::ComputeCell{T}) where {T} = (cc.value = convert(T, _calc(cc.fn, cc.inputs)))
