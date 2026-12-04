const NUM_FRAMES = 10
const MAX_PINS_VALUE = 10
const SType = UInt16
const ZERO = zero(SType)

"""
    BowlingGame()

Mutable state for a 10-pin bowling game, storing validated rolls in `rolls`.
"""
mutable struct BowlingGame
    rolls::Vector{SType}
    frame::Int
    first_roll::Union{Nothing,SType}
    bonus_left::Int
    done::Bool

    function BowlingGame()
        rolls = SType[]
        sizehint!(rolls, 21)
        new(rolls, 1, nothing, 0, false)
    end
end

"""
    roll!(game::BowlingGame, pins::Integer)

Record a roll of `pins` for `game` and return `game`.
"""
function roll!(game::BowlingGame, pins::Integer)
    pins isa Bool && throw(ArgumentError("pins cannot be a Bool"))
    (pins < 0 || pins > MAX_PINS_VALUE) &&
        throw(ArgumentError("pins must be between 0 and $(MAX_PINS_VALUE)"))
    game.done && throw(ArgumentError("Cannot roll after game is complete"))

    p = SType(pins)
    if game.frame ≤ NUM_FRAMES
        if game.first_roll === nothing
            if p == MAX_PINS_VALUE
                game.frame == NUM_FRAMES && (game.bonus_left = 2)
                game.frame += 1
            else
                game.first_roll = p
            end
        else
            game.first_roll + p > MAX_PINS_VALUE &&
                throw(ArgumentError("frame cannot be > $(MAX_PINS_VALUE)"))
            if game.frame == NUM_FRAMES
                if game.first_roll + p == MAX_PINS_VALUE
                    game.bonus_left = 1
                else
                    game.done = true
                end
            end
            game.first_roll = nothing
            game.frame += 1
        end
    else
        if game.bonus_left == 2
            game.first_roll = (p == MAX_PINS_VALUE) ? nothing : p
            game.bonus_left = 1
        else
            game.first_roll !== nothing &&
                game.first_roll + p > MAX_PINS_VALUE &&
                throw(ArgumentError("bonus rolls cannot be > $(MAX_PINS_VALUE)"))
            game.first_roll = nothing
            game.bonus_left = 0
            game.done = true
        end
    end

    push!(game.rolls, p)
    game
end

"""
    score(game::BowlingGame)

Compute the total score for a completed `BowlingGame` without mutating `game`.
"""
function score(game::BowlingGame)
    game.done || throw(ArgumentError("Cannot score an incomplete game"))

    rolls = game.rolls
    total = ZERO
    ix = 1

    for _ ∈ 1:NUM_FRAMES
        if rolls[ix] == MAX_PINS_VALUE
            total += MAX_PINS_VALUE + rolls[ix+1] + rolls[ix+2]
            ix += 1
        elseif rolls[ix] + rolls[ix+1] == MAX_PINS_VALUE
            total += MAX_PINS_VALUE + rolls[ix+2]
            ix += 2
        else
            total += rolls[ix] + rolls[ix+1]
            ix += 2
        end
    end

    total
end
