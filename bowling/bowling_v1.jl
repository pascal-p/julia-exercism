const NUM_FRAMES = 10
const MAX_PINS_VALUE = 10

const NInt = Union{Integer,Nothing}
const PairNInt = Pair{NInt,NInt}
const SType = UInt16  # Score Type
const ZERO = zero(SType)

mutable struct BowlingGame
    pins::Vector{PairNInt}
    pair::PairNInt
    ix::Int

    function BowlingGame()
        pins = Vector{PairNInt}(undef, NUM_FRAMES + 2)
        pair = PairNInt(nothing, nothing)
        new(pins, pair, 0)
    end
end

pair_sum(pair::PairNInt)::SType =
    SType(something(pair.first, ZERO) + something(pair.second, ZERO))

isstrike(pair::PairNInt)::Bool = pair.first == MAX_PINS_VALUE

isspare(pair::PairNInt)::Bool = !isstrike(pair) && pair_sum(pair) == MAX_PINS_VALUE

function update_pins!(game::BowlingGame)
    game.ix += 1
    game.pins[game.ix] = game.pair
    game.pair = nothing => nothing
end


"""
    roll!(game::BowlingGame, pins::Integer)

Record a roll of `pins` for `game` and return `game`.
"""
function roll!(game::BowlingGame, pins::Integer)
    pins isa Bool && throw(ArgumentError("pins cannot be a Bool"))
    (pins < 0 || pins > MAX_PINS_VALUE) &&
        throw(ArgumentError("pins cannot be more than $(MAX_PINS_VALUE) or less than 0"))
    p = SType(pins)

    if game.ix == NUM_FRAMES
        f10 = game.pins[NUM_FRAMES]
        if !isstrike(f10) && !isspare(f10)
            throw(ArgumentError("Cannot roll more"))
        elseif !isnothing(game.pair.first) && isnothing(game.pair.second)
            isspare(f10) && throw(ArgumentError("Cannot roll more"))
            p == MAX_PINS_VALUE && throw(ArgumentError("Current pins cannot be a strike"))
        end
    elseif game.ix == NUM_FRAMES + 1
        f10 = game.pins[NUM_FRAMES]
        isspare(f10) && throw(ArgumentError("Cannot roll more"))
        !isstrike(game.pins[game.ix]) && throw(ArgumentError("Cannot roll more"))
        !isnothing(game.pair.first) && throw(ArgumentError("Cannot roll more"))
    elseif game.ix ≥ NUM_FRAMES + 2
        throw(ArgumentError("Cannot roll more"))
    end

    # Record roll into current frame / pair
    if p == MAX_PINS_VALUE && isnothing(game.pair.first)
        game.pair = p => ZERO
        update_pins!(game)
    elseif isnothing(game.pair.first)
        game.pair = p => nothing
    elseif isnothing(game.pair.second)
        game.pair.first + p > MAX_PINS_VALUE &&
            throw(ArgumentError("frame cannot be > $(MAX_PINS_VALUE)"))
        game.pair = game.pair.first => p
        update_pins!(game)
    else
        throw(ArgumentError("pair is already full"))
    end

    return game
end

"""
    score(game::BowlingGame)

Compute the total score for a completed `BowlingGame` without mutating `game`.
"""
function score(game::BowlingGame)
    game.ix < NUM_FRAMES && throw(ArgumentError("Less than $(NUM_FRAMES) frames"))

    f10 = game.pins[NUM_FRAMES]
    n = game.ix
    extra = PairNInt[]

    if !isstrike(f10) && !isspare(f10)
        n > NUM_FRAMES && throw(
            ArgumentError(
                "Bonus roll(s) are not allowed unless last frame was spare or strike",
            ),
        )
    elseif isspare(f10)
        if n == NUM_FRAMES
            isnothing(game.pair.first) && throw(ArgumentError("Missing bonus rolls"))
            push!(extra, game.pair.first => ZERO)
        end
    else # isstrike(f10)
        if n == NUM_FRAMES
            throw(ArgumentError("Missing bonus rolls"))
        elseif n == NUM_FRAMES + 1 && isstrike(game.pins[NUM_FRAMES+1])
            isnothing(game.pair.first) && throw(
                ArgumentError("Cannot determine score as 10th and 11th frame were strike"),
            )
            push!(extra, game.pair.first => ZERO)
        end
    end

    npins = isempty(extra) ? view(game.pins, 1:n) : vcat(game.pins[1:n], extra)
    return calc_score(npins)
end

"""
    calc_score(npins::AbstractVector{PairNInt})

Calculate the score given the vector of frame pairs using a state stack
to track previous strikes and spares.
"""
function calc_score(npins::AbstractVector{PairNInt})
    n = length(npins)
    scores = fill(ZERO, n)
    stack = fill("", n + 1)
    stack[1] = "sentinelle"

    for (ix, p) ∈ enumerate(npins)
        cval = pair_sum(p)
        if iszero(cval)
            stack[ix+1] = "open"
            continue
        end

        if cval < MAX_PINS_VALUE
            stack[ix+1] = "open"
        elseif isstrike(p)
            stack[ix+1] = "strike"
        else
            stack[ix+1] = "spare"
        end

        if stack[ix] == "spare"
            scores[ix-1] += p.first
        elseif stack[ix] == "strike"
            scores[ix-1] += p.first != MAX_PINS_VALUE ? cval : p.first
            ix ≥ 3 && stack[ix-1] == "strike" && (scores[ix-2] += p.first)
        end

        scores[ix] = cval
    end

    return sum(view(scores, 1:NUM_FRAMES))
end
