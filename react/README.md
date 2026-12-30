# React

## Instructions

Implement a basic reactive system.

Reactive programming is a programming paradigm that focuses on how values
are computed in terms of each other to allow a change to one value to
automatically propagate to other values, like in a spreadsheet.

Implement a basic reactive system with cells with settable values ("input"
cells) and cells with values computed in terms of other cells ("compute"
cells). Implement updates so that when an input value is changed, values
propagate to reach a new stable system state.

In addition, compute cells should allow for registering change notification
callbacks.  Call a cell’s callbacks when the cell’s value in a new stable
state has changed from the previous stable state.

## Source

### Created by

- @cmccandless

### Contributed to by

- @Dog
- @N-Parsons
- @Nishant23
- @tqa236

### Adapted for julia

- @Corto, Apr 2022

## Lessons learned

- **Glitch-free topological propagation (Kahn's algorithm):** The original breadth-first `propagate` recalculated cells immediately as each upstream dependency updated, causing diamond graphs with asymmetric depths to evaluate intermediate glitch states and fire callbacks multiple times (or fire them even when the final stable value was unchanged). Collecting reachable `ComputeCell`s, evaluating them in topological order, and deferring `invoke_callbacks` until the whole subgraph reaches its new stable state eliminates glitches and guarantees every changed cell notifies callbacks once with a consistent view of all sibling cells.
- **Concrete field types and type generality:** Replaced `Vector{<:Cell{T}}` (an abstract `UnionAll` field type) with `Vector{Cell{T}}` while accepting `AbstractVector{<:Cell{T}}` in constructors, lifted the unnecessary `T <: Integer` bound on `Cell{T}`, added type-inferring `InputCell(v)` / `ComputeCell(inputs, fn)` constructors, and added `convert(T, val)` in `setproperty!` so compatible numeric types (e.g., `Int32` into `InputCell{Int64}`) work cleanly.
- **Safe callback iteration:** Iterating over `copy(cc.callbacks)` in `invoke_callbacks` avoids mutating-during-iteration hazards if a callback adds or removes callbacks.
- **Idiomatic Julia & docstrings:** Replaced splatted `vcat(ic.observers...)` queue rebuilding with typed vectors, used explicit `import Base: setproperty!`, short-circuit guards, `∈` / `∉` / `≠` operators, implicit final returns, and 4-space indented docstring signatures.
