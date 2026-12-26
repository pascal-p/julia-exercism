const DICE_SIDES = 6
const DICE_COUNT = 4
const VALID_RANGE = 3:18
const BASE_HITPOINTS = 10

"""
    DNDCharacter(strength, dexterity, constitution, intelligence, wisdom, charisma)
    DNDCharacter(; strength = ability(), dexterity = ability(), constitution = ability(),
                   intelligence = ability(), wisdom = ability(), charisma = ability())

A D&D character with six ability scores in `3:18` and initial `hitpoints`
equal to `10 + modifier(constitution)`.

Omitted keyword arguments are rolled randomly via [`ability`](@ref).
Throws `DomainError` if any ability score lies outside `3:18`.
"""
mutable struct DNDCharacter
    strength::Int
    dexterity::Int
    constitution::Int
    intelligence::Int
    wisdom::Int
    charisma::Int
    hitpoints::Int

    function DNDCharacter(
        strength::Integer,
        dexterity::Integer,
        constitution::Integer,
        intelligence::Integer,
        wisdom::Integer,
        charisma::Integer,
    )
        s = validate_ability(strength)
        d = validate_ability(dexterity)
        c = validate_ability(constitution)
        i = validate_ability(intelligence)
        w = validate_ability(wisdom)
        ch = validate_ability(charisma)
        new(s, d, c, i, w, ch, BASE_HITPOINTS + modifier(c))
    end
end

DNDCharacter(;
    strength::Integer = ability(),
    dexterity::Integer = ability(),
    constitution::Integer = ability(),
    intelligence::Integer = ability(),
    wisdom::Integer = ability(),
    charisma::Integer = ability(),
) = DNDCharacter(strength, dexterity, constitution, intelligence, wisdom, charisma)

"""
    modifier(score::Integer)

Return the D&D ability modifier `⌊(score - 10) / 2⌋` using exact integer arithmetic.
"""
modifier(score::Integer) = fld(score, 2) - 5
modifier(score::Unsigned) = signed(score ÷ 2) - 5

"""
    ability() -> Int

Roll four 6-sided dice and return the sum of the three highest rolls (`3:18`).
"""
function ability()
    total = 0
    lowest = DICE_SIDES
    for _ ∈ 1:DICE_COUNT
        roll = rand(1:DICE_SIDES)
        total += roll
        lowest = min(lowest, roll)
    end
    total - lowest
end

##
## Internal Helpers
##

function validate_ability(score::Integer)
    score ∈ VALID_RANGE ||
        throw(DomainError(score, "ability score must be in $(VALID_RANGE)"))
    Int(score)
end
