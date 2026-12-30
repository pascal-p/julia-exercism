let src = joinpath(@__DIR__, "src")
    src ∈ LOAD_PATH || push!(LOAD_PATH, src)
end

using YaGame
using YaPlayer

"""
    play(game::Game, x_player::APlayer, o_player::APlayer; disp_game=true, tsleep=0.2)

Play a full tic-tac-toe match between `x_player` (`:X`) and `o_player` (`:O`).
Returns the winning player's `Symbol`, or `nothing` on a tie.
"""
function play(
    game::Game,
    x_player::APlayer,
    o_player::APlayer;
    disp_game::Bool = true,
    tsleep::Real = 0.2,
)
    (
        x_player ≠ o_player &&
        player_symbol(x_player) == Player_Symbols[1] &&
        player_symbol(o_player) == Player_Symbols[2]
    ) || throw(ArgumentError("Expected distinct :X and :O players"))

    disp_game && show_num(Base.stdout, game)
    symbol = player_symbol(x_player)

    while has_empty_cells(game)
        cell =
            symbol == player_symbol(x_player) ? get_move(x_player, game) :
            get_move(o_player, game)

        if move!(game, cell, symbol)
            if disp_game
                println("$(symbol) plays move to cell $(cell)")
                show(Base.stdout, game)
                println()
            end

            if !isnothing(game.current_winner)
                disp_game && println("$(symbol) wins!")
                return symbol
            end

            symbol =
                symbol == player_symbol(x_player) ? player_symbol(o_player) :
                player_symbol(x_player)
        end

        disp_game && sleep(tsleep)
    end

    disp_game && println("Tie!")
    nothing
end

"""
    interactive_play(n::Int=3)

Run a single displayed `n × n` match between a random `:X` player and a minimax `:O` player.
"""
function interactive_play(n::Int = 3)
    x_player, o_player = RPlayer(Player_Symbols[1]), CPlayer(Player_Symbols[2])
    play(Game(n), x_player, o_player)
end

"""
    simulation(; m::Int=1000, n::Int=3)

Simulate `m` games of `n × n` tic-tac-toe (`RPlayer(:X)` vs `CPlayer(:O)`) and
return `(o_wins, x_wins, n_ties)`.
"""
function simulation(; m::Int = 1000, n::Int = 3)
    o_nwin, x_nwin, n_tie = 0, 0, 0
    x_player, o_player = RPlayer(Player_Symbols[1]), CPlayer(Player_Symbols[2])

    for _ ∈ 1:m
        outcome = play(Game(n), x_player, o_player; disp_game = false)
        if isnothing(outcome)
            n_tie += 1
        elseif outcome == :O
            o_nwin += 1
        else
            x_nwin += 1
        end
    end

    println("o_wins: $(o_nwin), x_wins: $(x_nwin), n_ties: $(n_tie)")
    (o_nwin, x_nwin, n_tie)
end
