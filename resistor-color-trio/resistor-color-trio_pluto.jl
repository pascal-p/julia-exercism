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

# ╔═╡ 44444444-4444-4444-8444-444444444401
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ 44444444-4444-4444-8444-444444444402
md"""
# Resistor Color Trio

Decode three resistor color bands into a formatted resistance label (`ohms`, `kiloohms`, `megaohms`, `gigaohms`).
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`resistor-color-trio.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("resistor-color-trio.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
const BAND_COLORS = [
    "black",
    "brown",
    "red",
    "orange",
    "yellow",
    "green",
    "blue",
    "violet",
    "grey",
    "white",
]

# ╔═╡ 44444444-4444-4444-8444-444444444407
md"""
- **Band 1 (tens):** $(@bind band1 PlutoUI.Select(BAND_COLORS; default = "orange"))
- **Band 2 (ones):** $(@bind band2 PlutoUI.Select(BAND_COLORS; default = "orange"))
- **Band 3 (multiplier):** $(@bind band3 PlutoUI.Select(BAND_COLORS; default = "orange"))
"""

# ╔═╡ 44444444-4444-4444-8444-444444444408
begin
    bands = [band1, band2, band3]
    result = label(bands)
    d₁, d₂, mult = color_value.(bands)
    md"""
    **Bands:** `$(bands)` → digits `$(d₁)$(d₂)` × `10^$(mult)`

    **Label:** **`$(result)`**
    """
end

# ╔═╡ 44444444-4444-4444-8444-444444444409
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444410
begin
    @testset "Core resistor labels" begin
        @test label(["orange", "orange", "black"]) == "33 ohms"
        @test label(["blue", "grey", "brown"]) == "680 ohms"
        @test label(["red", "black", "red"]) == "2 kiloohms"
        @test label(["green", "brown", "orange"]) == "51 kiloohms"
        @test label(["yellow", "violet", "yellow"]) == "470 kiloohms"
        @test label(["orange", "orange", "red"]) == "3300 ohms"
    end

    @testset "Prefixes & edge cases" begin
        @test label(["black", "black", "black"]) == "0 ohms"
        @test label(["black", "brown", "black"]) == "1 ohm"
        @test label(["blue", "violet", "blue"]) == "67 megaohms"
        @test label(["white", "white", "white"]) == "99 gigaohms"
        @test label(["blue", "green", "yellow", "orange"]) == "650 kiloohms"
        @test label(split("orange-orange-black", '-')) == "33 ohms"
        @test_throws ArgumentError label(["invalid", "black", "black"])
        @test_throws ArgumentError label(["orange", "orange"])
    end
end

# ╔═╡ Cell order:
# ╠═44444444-4444-4444-8444-444444444401
# ╟─44444444-4444-4444-8444-444444444402
# ╟─44444444-4444-4444-8444-444444444403
# ╠═44444444-4444-4444-8444-444444444404
# ╟─44444444-4444-4444-8444-444444444405
# ╠═44444444-4444-4444-8444-444444444406
# ╟─44444444-4444-4444-8444-444444444407
# ╠═44444444-4444-4444-8444-444444444408
# ╟─44444444-4444-4444-8444-444444444409
# ╠═44444444-4444-4444-8444-444444444410
