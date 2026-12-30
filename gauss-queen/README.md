# N-Queens (Gauss Queen)

Solve the N-queens puzzle using backtracking: place `n` queens on an `n × n`
chessboard so that no two queens attack each other (no shared row, column, or
diagonal).

## Source

Classic backtracking puzzle — https://en.wikipedia.org/wiki/Eight_queens_puzzle
(for `n = 8`, there are 92 distinct solutions counting rotations and reflections).

## Lessons learned

- **Generic `Queen{T<:Integer}` instead of hardcoded `Int32`:** The original `Queen(n::DT)` and solver methods accepted only `Int32`, throwing `MethodError` on default `Int64` inputs like `Queen(8)`. Parameterizing `struct Queen{T<:Integer}` keeps `Int32` compatibility while supporting any non-boolean `Integer` type.
- **Eliminated closure boxing in `queen_sols`:** Capturing and mutating `cnt` inside the nested `_place_next_queen` closure forced a `Core.Box` heap allocation on every update (`365.10 k` allocations / `5.57 MiB` for `n = 14`). Returning the subtree count directly from `_place_next_queen(r::T)::Int` eliminated those allocations (`1.58 k` / `25 KiB`) and avoided `Int32` overflow on larger boards.
- **Input validation with `ArgumentError`:** Replaced `@assert` checks (which can be disabled) with explicit `ArgumentError` guards in `Queen`, `queen_1sol`, and `pos_not_taken`, and rejected `Bool` inputs in `Queen`.
- **Cleaner board formatting & docstring placement:** Moved the file-level docstring off `const DT = Int32` onto `struct Queen`, accepted an optional `io::IO = stdout` parameter in `display_sol`, replaced repeated string concatenation with direct `println(io, ...)` calls, and added 4-space indented docstring signatures to all functions.

## Version compatibility
This exercise has been tested on Julia versions >=1.0.
