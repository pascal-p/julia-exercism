# Robot Simulator

Write a robot simulator.

A robot factory's test facility needs a program to verify robot movements.

The robots have three possible movements:

- turn right
- turn left
- advance

Robots are placed on a hypothetical infinite grid, facing a particular
direction (north, east, south, or west) at a set of {x,y} coordinates,
e.g., {3,8}, with coordinates increasing to the north and east.

The robot then receives a number of instructions, at which point the
testing facility verifies the robot's new position, and in which
direction it is pointing.

- The letter-string "RAALAL" means:
  - Turn right
  - Advance twice
  - Turn left
  - Advance once
  - Turn left yet again
- Say a robot starts at {7, 3} facing north. Then running this stream
  of instructions should leave it at {9, 4} facing west.

## Source

Inspired by an interview question at a famous company.

## Lessons learned

- **Immutable `Point{T}` and concrete `Robot{T}`:** Replacing `mutable struct Point` and abstract `pos::Point` on `Robot` with immutable `struct Point{T<:Integer}` and parameterized `mutable struct Robot{T<:Integer}` eliminates silent position aliasing (where a saved `p0 = position(r)` mutated on later `advance!(r)` calls) and removes dynamic boxing on every move. Rejecting `Bool <: Integer` in `Point` constructors prevents `Point{Bool}` from failing on `advance!` when `Bool + Bool` promotes to `Int`.
- **`Base` contracts (`==`, `hash`, `iszero`, `position`):** Explicitly imported `Base: ==, hash, iszero, position` instead of shadowing `Base.position`/`Base.iszero`; fixed `Point` equality to compare values across integer widths (`Point(Int32(1), Int32(2)) == Point(1, 2)`) with a matching `hash` method so `Set`/`Dict` lookups stay consistent.
- **Type-safe `@enum Heading` & strong exception guarantee in `move!`:** Replaced raw integer constants `1..4` and `@assert` checks with `@enum Heading::UInt8 NORTH=0 EAST=1 SOUTH=2 WEST=3` (allowing branchless `(UInt8(dir) ± 0x01) & 0x03` rotations), generalized `move!` to `AbstractString` without allocating `uppercase(instructions)`, and validated all instructions before mutating `r` so invalid inputs like `"LAMB"` leave `r` untouched.
- **Idiomatic Julia style:** Removed `Symbol`-dispatched `incr`/`decr` helpers, used short-circuit guards with `∈`, implicit final returns, and docstrings with 4-space indented signatures above every public type and function.

## Interactive Notebook

Launch the Pluto notebook from inside `robot-simulator/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./robot-simulator_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
