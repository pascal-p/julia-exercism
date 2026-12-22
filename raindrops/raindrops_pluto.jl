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
# Raindrops

Convert an integer into raindrop sounds based on its factors `3` (`"Pling"`), `5` (`"Plang"`), and `7` (`"Plong"`), or its decimal digits otherwise.
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`raindrops.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("raindrops.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
@bind number PlutoUI.Slider(-105:105; default = 30, show_value = true)

# ╔═╡ 44444444-4444-4444-8444-444444444407
begin
    matched = [
        "$(factor) → `\"$(sound)\"`" for (factor, sound) ∈ SOUNDS if iszero(number % factor)
    ]
    factors_summary = isempty(matched) ? "none" : join(matched, ", ")
    md"""
    - **Input:** `$(number)`
    - **Matched factors:** $(factors_summary)
    - **Output:** `$(repr(raindrops(number)))`
    """
end

# ╔═╡ 44444444-4444-4444-8444-444444444408
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444409
begin
    @testset "All 8 factor combinations" begin
        @test raindrops(34) == "34"
        @test raindrops(3) == "Pling"
        @test raindrops(5) == "Plang"
        @test raindrops(28) == "Plong"
        @test raindrops(30) == "PlingPlang"
        @test raindrops(21) == "PlingPlong"
        @test raindrops(35) == "PlangPlong"
        @test raindrops(105) == "PlingPlangPlong"
    end

    @testset "Edge cases" begin
        @test raindrops(0) == "PlingPlangPlong"
        @test raindrops(-15) == "PlingPlang"
        @test raindrops(-1) == "-1"
        @test raindrops(typemax(Int)) == "Plong"
        @test raindrops(BigInt(105)) == "PlingPlangPlong"
        @test_throws ArgumentError raindrops(true)
        @test_throws ArgumentError raindrops(false)
    end
end

# ╔═╡ Cell order:
# ╠═44444444-4444-4444-8444-444444444401
# ╟─44444444-4444-4444-8444-444444444402
# ╟─44444444-4444-4444-8444-444444444403
# ╠═44444444-4444-4444-8444-444444444404
# ╟─44444444-4444-4444-8444-444444444405
# ╠═44444444-4444-4444-8444-444444444406
# ╠═44444444-4444-4444-8444-444444444407
# ╟─44444444-4444-4444-8444-444444444408
# ╠═44444444-4444-4444-8444-444444444409
