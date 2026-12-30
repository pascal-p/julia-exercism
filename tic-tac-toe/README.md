# Tic-Tac-Toe

An `n × n` tic-tac-toe implementation in Julia (`YaGame`, `YaPlayer`, and `tic_tac_toe.jl`) supporting human (`HPlayer`), random (`RPlayer`), and alpha-beta pruned minimax (`CPlayer`) players.

## Lessons learned

- **Minimax endgame random-move bug:** `get_move(cp::CPlayer, game)` checked `(length ∘ available_moves)(game) == game.n` instead of `game.n * game.n`, causing the computer player to pick a random move whenever 3 cells remained on a 3×3 board instead of taking an immediate win or blocking an immediate loss.
- **Concrete `(Int, Int)` minimax return instead of `Dict{Symbol, Union{Float32, Nothing}}`:** Returning a heap-allocated `Dict` with `Float32` positions and scores on every recursive node caused massive allocations and precision loss. Returning a concrete `(best_pos, best_score)::Tuple{Int, Int}` with exact `Int` bounds (`typemin(Int)` / `typemax(Int)`) eliminates per-node heap allocations and is fully type-stable.
- **Zero-allocation win checks:** Replaced `join(...) == String(player)^n` string construction in `_win_row`, `_win_col`, and `_win_diag` with `all(==(player), @view game.board[...])` using exact index ranges.
- **Respecting `Base.repr` and `==` contracts:** Stopped overloading `Base.repr(::APlayer)` to return a `Symbol` (violating `Base.repr`'s `String` contract) in favor of `player_symbol(p)`. Removed the custom `==` that compared `HPlayer(:X) == RPlayer(:X)` as `true`, letting Julia's default struct equality check both type and field.
- **`mutable struct` and input validation:** Replaced the 1-element `Vector{Union{Symbol,Nothing}}` wrapper for `current_winner` with a `mutable struct Game` field, replaced `@assert` guards with `ArgumentError` checks across `Game`, `move!`, `reset!`, players, and `play`, implemented `HPlayer` input reading via `IO`, and used `ndigits`, `÷`/`cld`, `count`, `∈`, implicit final returns, and 4-space indented docstrings.
