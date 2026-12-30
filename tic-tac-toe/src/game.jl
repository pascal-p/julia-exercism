abstract type AbstractGame end

const EMPTY_SYMB = :_

"""
    Game(n::Int=3)

An `n × n` tic-tac-toe board with 0-based cell indices `0:(n^2 - 1)`.
Throws `ArgumentError` if `n < 3`.
"""
mutable struct Game <: AbstractGame
    n::Int
    board::Vector{Symbol}
    current_winner::Union{Symbol,Nothing}

    function Game(n::Int = 3)
        n ≥ 3 || throw(ArgumentError("Board size must be ≥ 3, got $n"))
        new(n, fill(EMPTY_SYMB, n * n), nothing)
    end
end

"""
    reset!(game::Game, cell::Int)

Clear `cell` back to empty and reset `game.current_winner` to `nothing`.
Returns `game`.
"""
function reset!(game::Game, cell::Int)
    (0 ≤ cell < game.n * game.n) || throw(ArgumentError("Cell out of bounds: $cell"))
    game.board[cell+1] = EMPTY_SYMB
    game.current_winner = nothing
    game
end

"""
    move!(game::Game, cell::Int, player::Symbol)

Place `player` at 0-based `cell` and update `game.current_winner` if the move wins.
Throws `ArgumentError` if `cell` is out of bounds or already occupied.
"""
function move!(game::Game, cell::Int, player::Symbol)
    (0 ≤ cell < game.n * game.n) || throw(ArgumentError("Cell out of bounds: $cell"))
    game.board[cell+1] == EMPTY_SYMB ||
        throw(ArgumentError("Cell $cell is already occupied"))

    game.board[cell+1] = player
    _is_winning_move(game, cell, player) && (game.current_winner = player)
    true
end

"""
    has_empty_cells(game::Game)

Return `true` if at least one cell on `game` is empty.
"""
has_empty_cells(game::Game) = EMPTY_SYMB ∈ game.board

"""
    num_empty_cells(game::Game)

Return the number of empty cells remaining on `game`.
"""
num_empty_cells(game::Game) = count(==(EMPTY_SYMB), game.board)

"""
    available_moves(game::Game)

Return a `Vector{Int}` of all 0-based empty cell indices on `game`.
"""
available_moves(game::Game) =
    [ix - 1 for ix ∈ eachindex(game.board) if game.board[ix] == EMPTY_SYMB]

function Base.show(io::IO, game::Game)
    n = game.n
    n_digits = ndigits(n * n)
    npre = (n_digits + 1) ÷ 2
    npost = cld(n_digits + 1, 2)
    sep = "|" * ("-"^(n_digits + 2) * "|")^n
    println(io, sep)
    for row ∈ 1:n
        k = (row - 1) * n
        for col ∈ (1+k):(n+k)
            print(io, "|", " "^npre, game.board[col], " "^npost)
        end
        println(io, "|")
        println(io, sep)
    end
end

"""
    show_num(io::IO, game::Game)

Print a grid showing the 0-based cell indices of `game` to `io`.
"""
function show_num(io::IO, game::Game)
    n = game.n
    n_digits = ndigits(n * n)
    max_len = n_digits + 2
    sep = "|" * ("-"^max_len * "|")^n
    println(io, sep)
    for jx ∈ 1:n
        k = (jx - 1) * n
        for ix ∈ (1+k):(n+k)
            s = string(ix - 1)
            print(io, "| ", s, " "^(max_len - 1 - length(s)))
        end
        println(io, "|")
        println(io, sep)
    end
end

## Internal Helpers

function _is_winning_move(game::Game, cell::Int, player::Symbol)
    _win_row(game, cell, player) ||
        _win_col(game, cell, player) ||
        _win_diag(game, cell, player)
end

function _win_row(game::Game, cell::Int, player::Symbol)
    n = game.n
    rn = cell ÷ n
    all(==(player), @view game.board[(rn*n+1):((rn+1)*n)])
end

function _win_col(game::Game, cell::Int, player::Symbol)
    n = game.n
    cn = cell % n
    all(==(player), @view game.board[(cn+1):n:(n*n)])
end

function _win_diag(game::Game, cell::Int, player::Symbol)
    n = game.n
    if cell % (n + 1) == 0 && all(==(player), @view game.board[1:(n+1):(n*n)])
        return true
    end
    0 < cell < n * n - 1 &&
        cell % (n - 1) == 0 &&
        all(==(player), @view game.board[n:(n-1):(n*(n-1)+1)])
end
