(@__DIR__) ∈ LOAD_PATH || push!(LOAD_PATH, @__DIR__)

using Random
using YaGame

"""
    APlayer

Abstract supertype for tic-tac-toe players ([`HPlayer`](@ref),
[`RPlayer`](@ref), [`CPlayer`](@ref)).
"""
abstract type APlayer end

const Player_Symbols = (:X, :O)

"""
    HPlayer(symb::Symbol)

Human player reading moves from an `IO` stream.
"""
struct HPlayer <: APlayer
    symbol::Symbol

    function HPlayer(symb::Symbol)
        symb ∈ Player_Symbols || throw(ArgumentError("Invalid player symbol: $symb"))
        new(symb)
    end
end

"""
    RPlayer(symb::Symbol)

Random player choosing uniformly from available moves.
"""
struct RPlayer <: APlayer
    symbol::Symbol

    function RPlayer(symb::Symbol)
        symb ∈ Player_Symbols || throw(ArgumentError("Invalid player symbol: $symb"))
        new(symb)
    end
end

"""
    CPlayer(symb::Symbol)

Computer player using alpha-beta pruned minimax search.
"""
struct CPlayer <: APlayer
    symbol::Symbol

    function CPlayer(symb::Symbol)
        symb ∈ Player_Symbols || throw(ArgumentError("Invalid player symbol: $symb"))
        new(symb)
    end
end

"""
    player_symbol(p::APlayer)

Return the board `Symbol` (`:X` or `:O`) belonging to player `p`.
"""
player_symbol(p::APlayer) = p.symbol

"""
    get_move(p::APlayer, game::Game; io::IO=stdin)

Select the next 0-based cell index for player `p` on `game`.
"""
function get_move(hp::HPlayer, game::Game; io::IO = stdin)
    avail = available_moves(game)
    isempty(avail) && throw(ArgumentError("No available moves"))
    while !eof(io)
        val = tryparse(Int, strip(readline(io)))
        !isnothing(val) && val ∈ avail && return val
    end
    throw(EOFError())
end

get_move(rp::RPlayer, game::Game) = rand(available_moves(game))

function get_move(cp::CPlayer, game::Game)
    n_empty = num_empty_cells(game)
    n_empty == 0 && throw(ArgumentError("No available moves"))
    n_empty == game.n * game.n && return rand(available_moves(game))

    pos, _ = _minimax(game, cp.symbol, true)
    pos
end

## Internal Helpers

function _minimax(
    game::Game,
    cplayer::Symbol,
    maxp::Bool;
    α::Int = typemin(Int),
    β::Int = typemax(Int),
)
    max_p = maxp ? cplayer : _other_player(cplayer)
    oth_p = _other_player(cplayer)

    if game.current_winner == oth_p
        return (-1, _score_fn(game, max_p, oth_p))
    elseif !has_empty_cells(game)
        return (-1, 0)
    end

    best_pos = -1
    best_score = maxp ? typemin(Int) : typemax(Int)

    for poss_move ∈ available_moves(game)
        move!(game, poss_move, cplayer)
        _, sim_score = _minimax(game, oth_p, !maxp; α, β)
        reset!(game, poss_move)

        if maxp
            if sim_score > best_score
                best_score = sim_score
                best_pos = poss_move
            end
            α = max(α, best_score)
        else
            if sim_score < best_score
                best_score = sim_score
                best_pos = poss_move
            end
            β = min(β, best_score)
        end
        α ≥ β && break
    end

    (best_pos, best_score)
end

_other_player(symb::Symbol) =
    symb == Player_Symbols[1] ? Player_Symbols[2] : Player_Symbols[1]

function _score_fn(game::Game, max_p::Symbol, oth_p::Symbol)
    sign_val = max_p == oth_p ? 1 : -1
    (num_empty_cells(game) + 1) * sign_val
end
