abstract type Cell{T} end

mutable struct InputCell{T} <: Cell{T}
    value::T
    observers::Set{Cell{T}}

    InputCell{T}(value) where {T} = new{T}(convert(T, value), Set{Cell{T}}())
end
InputCell(value::T) where {T} = InputCell{T}(value)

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

## InputCell API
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
            if obs isa ComputeCell{T} && obs ∉ reachable
                push!(stack, obs)
            end
        end
    end

    # Compute in-degrees within the reachable subgraph for topological sort
    indeg = Dict{ComputeCell{T},Int}(cell => 0 for cell ∈ reachable)
    for cell ∈ reachable
        for obs ∈ cell.observers
            if obs isa ComputeCell{T} && haskey(indeg, obs)
                indeg[obs] += 1
            end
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

function Base.setproperty!(ic::InputCell{T}, symb::Symbol, val) where {T}
    if symb === :value
        new_val = convert(T, val)
        ex_val = ic.value
        setfield!(ic, :value, new_val)
        ex_val ≠ new_val && propagate(ic)
        new_val
    else
        throw(KeyError("attribute $(symb) not supported"))
    end
end

## ComputeCell API
add_callback(cc::ComputeCell, cb::Function) = push!(cc.callbacks, cb)
remove_callback(cc::ComputeCell, cb::Function) = delete!(cc.callbacks, cb)

function invoke_callbacks(cc::ComputeCell)
    for cb ∈ copy(cc.callbacks)
        cb(cc.value)
    end
end

calc(cc::ComputeCell{T}) where {T} = (cc.value = convert(T, _calc(cc.fn, cc.inputs)))
