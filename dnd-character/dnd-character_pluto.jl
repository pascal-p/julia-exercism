### A Pluto.jl notebook ###
# v0.20.4

using Markdown
using InteractiveUtils

# This Pluto notebook uses @bind for interactivity. When running this notebook outside of Pluto, the following 'mock version' of @bind gives bound values a default value.
macro bind(def, element)
    #! format: off
    return quote
        local iv = try Base.loaded_modules[Base.PkgId(Base.UUID("6e696c72-6542-2067-7265-42206c756150"), "AbstractPlutoDingetjes")].Bonds.initial_value catch; b -> missing; end
        local el = $(esc(element))
        global $(esc(def)) = Core.applicable(Base.get, el) ? Base.get(el) : iv(el)
        el
    end
    #! format: on
end

# ╔═╡ d4dc0001-0001-4000-8000-000000000001
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ d4dc0001-0001-4000-8000-000000000002
md"""
# D&D Character

Generate a Dungeons & Dragons character with six abilities rolled as `4d6` drop lowest (`3:18`) and initial hitpoints `10 + modifier(constitution)`, where `modifier(score) = ⌊(score - 10) / 2⌋`.
"""

# ╔═╡ d4dc0001-0001-4000-8000-000000000003
md"""
## Solution (`dnd-character.jl`)
"""

# ╔═╡ d4dc0001-0001-4000-8000-000000000004
include("dnd-character.jl")

# ╔═╡ d4dc0001-0001-4000-8000-000000000005
md"""
## Interactive Explorer
"""

# ╔═╡ d4dc0001-0001-4000-8000-000000000006
@bind reroll PlutoUI.CounterButton("Roll new character")

# ╔═╡ d4dc0001-0001-4000-8000-000000000007
begin
    reroll
    hero = DNDCharacter()
    md"""
    **Rolled Character** (roll #$(reroll + 1)):

    | Ability | Score | Modifier |
    | :--- | ---: | ---: |
    | Strength | $(hero.strength) | $(modifier(hero.strength)) |
    | Dexterity | $(hero.dexterity) | $(modifier(hero.dexterity)) |
    | Constitution | $(hero.constitution) | $(modifier(hero.constitution)) |
    | Intelligence | $(hero.intelligence) | $(modifier(hero.intelligence)) |
    | Wisdom | $(hero.wisdom) | $(modifier(hero.wisdom)) |
    | Charisma | $(hero.charisma) | $(modifier(hero.charisma)) |

    **Initial Hitpoints:** `10 + $(modifier(hero.constitution)) = $(hero.hitpoints)`
    """
end

# ╔═╡ d4dc0001-0001-4000-8000-000000000008
md"""
Constitution explorer: $(@bind con_score PlutoUI.Slider(3:18; default = 14, show_value = true))
"""

# ╔═╡ d4dc0001-0001-4000-8000-000000000009
md"""
- **Constitution:** `$(con_score)`
- **Modifier:** `$(modifier(con_score))`
- **Initial Hitpoints:** `$(10 + modifier(con_score))`
"""

# ╔═╡ d4dc0001-0001-4000-8000-000000000010
md"""
## Test Suite
"""

# ╔═╡ d4dc0001-0001-4000-8000-000000000011
begin
    @testset "Ability modifier" begin
        @test modifier(3) == -4
        @test modifier(10) == 0
        @test modifier(11) == 0
        @test modifier(18) == 4
        @test modifier(10^18 + 1) == 5 * 10^17 - 5
        @test modifier(typemin(Int)) == fld(typemin(Int), 2) - 5
        @test modifier(UInt8(3)) == -4
        @test modifier(typemax(UInt64)) == typemax(Int64) - 5
    end

    @testset "Character generation & validation" begin
        @test all(T -> T === Int, fieldtypes(DNDCharacter))
        c = DNDCharacter()
        @test all(
            s -> 3 ≤ s ≤ 18,
            (c.strength, c.dexterity, c.constitution, c.intelligence, c.wisdom, c.charisma),
        )
        @test c.hitpoints == 10 + modifier(c.constitution)
        p = DNDCharacter(intelligence = 17, constitution = 10)
        @test p.intelligence == 17 && p.constitution == 10 && p.hitpoints == 10
        @test_throws DomainError DNDCharacter(intelligence = 20)
        @test_throws DomainError DNDCharacter(charisma = -1)
    end
end

# ╔═╡ Cell order:
# ╠═d4dc0001-0001-4000-8000-000000000001
# ╟─d4dc0001-0001-4000-8000-000000000002
# ╟─d4dc0001-0001-4000-8000-000000000003
# ╠═d4dc0001-0001-4000-8000-000000000004
# ╟─d4dc0001-0001-4000-8000-000000000005
# ╠═d4dc0001-0001-4000-8000-000000000006
# ╠═d4dc0001-0001-4000-8000-000000000007
# ╠═d4dc0001-0001-4000-8000-000000000008
# ╠═d4dc0001-0001-4000-8000-000000000009
# ╟─d4dc0001-0001-4000-8000-000000000010
# ╠═d4dc0001-0001-4000-8000-000000000011
