const DICE_NB_FACES = 6
const VALID_RANGE = 3:18 # (3 * 1) : (3 * 6)


mutable struct DNDCharacter
    strength::Int
    dexterity::Int
    constitution::Int
    intelligence::Int
    wisdom::Int
    charisma::Int
    hitpoints::Int

    function DNDCharacter(
        s::Integer,
        d::Integer,
        c::Integer,
        i::Integer,
        w::Integer,
        ch::Integer,
    )
        valid_fv(s, d, c, i, w, ch)
        hitpoints = 10 + modifier(Int(c))
        new(Int(s), Int(d), Int(c), Int(i), Int(w), Int(ch), hitpoints)
    end
end

function DNDCharacter(;
    strength::Integer = ability(),
    dexterity::Integer = ability(),
    constitution::Integer = ability(),
    intelligence::Integer = ability(),
    wisdom::Integer = ability(),
    charisma::Integer = ability(),
)
    DNDCharacter(strength, dexterity, constitution, intelligence, wisdom, charisma)
end


function valid_fv(fva::Vararg{Integer,6})
    for fv in fva
        valid_fv(fv)
    end
end

function valid_fv(fv::Integer)
    fv ∈ VALID_RANGE || throw(DomainError(fv, "field value must be in $(VALID_RANGE)"))
end


function modifier(ability::Integer)
    fld(ability, 2) - 5
end

function modifier(ability::Unsigned)
    signed(ability ÷ 2) - 5
end


function ability()
    sort(rand(1:DICE_NB_FACES, 4), rev = true)[1:(end-1)] |> sum
end
