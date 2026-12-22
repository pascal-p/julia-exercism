const SOUNDS = ((3, "Pling"), (5, "Plang"), (7, "Plong"))

"""
    raindrops(number::Integer) -> String

Convert `number` into a raindrop sound string based on its factors 3, 5, and 7:

- Factor 3 → `"Pling"`
- Factor 5 → `"Plang"`
- Factor 7 → `"Plong"`
- Otherwise → the decimal digits of `number`

Rejects `Bool` (which is a subtype of `Integer` in Julia) with an `ArgumentError`.
"""
function raindrops(number::Integer)
    io = IOBuffer()
    for (factor, sound) ∈ SOUNDS
        iszero(number % factor) && print(io, sound)
    end
    iszero(position(io)) ? string(number) : String(take!(io))
end

raindrops(::Bool) = throw(ArgumentError("expected an integer, not Bool"))
