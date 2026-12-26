# canonical data version: 1.1.0
using Test

include("dnd-character.jl")

function ischaracter(c::DNDCharacter)
    3 ≤ c.strength ≤ 18 &&
        3 ≤ c.dexterity ≤ 18 &&
        3 ≤ c.constitution ≤ 18 &&
        3 ≤ c.intelligence ≤ 18 &&
        3 ≤ c.wisdom ≤ 18 &&
        3 ≤ c.charisma ≤ 18 &&
        c.hitpoints == 10 + modifier(c.constitution)
end

@testset "ability modifier" begin
    @test modifier(3) == -4
    @test modifier(4) == -3
    @test modifier(5) == -3
    @test modifier(6) == -2
    @test modifier(7) == -2
    @test modifier(8) == -1
    @test modifier(9) == -1
    @test modifier(10) == 0
    @test modifier(11) == 0
    @test modifier(12) == 1
    @test modifier(13) == 1
    @test modifier(14) == 2
    @test modifier(15) == 2
    @test modifier(16) == 3
    @test modifier(17) == 3
    @test modifier(18) == 4
end

@testset "random ability is within range" begin
    abil = ability()
    @test abil >= 3 && abil <= 18
end

@testset "pseudo-random character is valid" begin
    characters = DNDCharacter[]

    for i = 1:10
        c = DNDCharacter()

        @testset "pseudo-random character is valid and unique in history" begin
            @test ischaracter(c)
            @test !in(c, characters)
        end

        push!(characters, c)
    end
end

@testset "partial pseudo-random character is valid" begin
    ch = DNDCharacter(intelligence = 17, constitution = 10)
    @test ischaracter(ch)

    @test modifier(ch.constitution) == 0
    @test ch.hitpoints == 10 + modifier(ch.constitution)
end

@testset "character validity" begin
    @test_throws DomainError DNDCharacter(intelligence = 20)
    @test_throws DomainError DNDCharacter(charisma = -1)
end

@testset "Edge cases" begin
    # Exact integer modifier without float precision loss, overflow, or unsigned underflow
    @test modifier(0) == -5
    @test modifier(20) == 5
    @test modifier(10^18 + 1) == 5 * 10^17 - 5
    @test modifier(typemin(Int)) == fld(typemin(Int), 2) - 5
    @test modifier(Int32(3)) == -4
    @test modifier(BigInt(10)^30 + 1) == BigInt(5) * BigInt(10)^29 - 5
    @test modifier(UInt8(0)) == -5
    @test modifier(UInt8(3)) == -4
    @test modifier(UInt8(18)) == 4
    @test modifier(UInt64(3)) == -4
    @test modifier(typemax(UInt64)) == typemax(Int64) - 5
    @test modifier(UInt128(3)) == -4
    @test modifier(typemax(UInt128)) == typemax(Int128) - 5

    # Concrete struct field types
    @test all(T -> T === Int, fieldtypes(DNDCharacter))

    # Positional constructor & boundary values (3 and 18)
    c_min = DNDCharacter(3, 3, 3, 3, 3, 3)
    @test ischaracter(c_min) && c_min.hitpoints == 6
    c_max = DNDCharacter(18, 18, 18, 18, 18, 18)
    @test ischaracter(c_max) && c_max.hitpoints == 14
    c_mix = DNDCharacter(Int32(10), Int8(12), Int16(14), UInt8(16), 8, 15)
    @test ischaracter(c_mix) && c_mix.hitpoints == 12

    # Partial keyword constructor rolls random defaults for omitted abilities
    partials = [DNDCharacter(intelligence = 17, constitution = 10) for _ ∈ 1:50]
    @test all(
        c -> c.intelligence == 17 && c.constitution == 10 && c.hitpoints == 10,
        partials,
    )
    @test length(unique(c.strength for c ∈ partials)) > 1

    # Random ability distribution sanity check
    rolls = [ability() for _ ∈ 1:200]
    @test all(r -> r isa Int && 3 ≤ r ≤ 18, rolls)
    @test length(unique(rolls)) > 1

    # Boundary and Bool validation with proper DomainError value
    for bad ∈ (2, 19, 0, -1, true, false)
        err = try
            DNDCharacter(strength = bad)
            nothing
        catch e
            e
        end
        @test err isa DomainError
        @test err.val === bad
    end
end
