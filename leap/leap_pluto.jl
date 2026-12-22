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
# Leap

Determine whether a given year is a leap year in the (proleptic) Gregorian calendar: divisible by `4`, except centuries not divisible by `400`.
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`leap.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("leap.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
@bind year PlutoUI.NumberField(-10000:10000; default = 2024)

# ╔═╡ 44444444-4444-4444-8444-444444444407
begin
    d4 = iszero(year % 4)
    d100 = iszero(year % 100)
    d400 = iszero(year % 400)
    verdict = is_leap_year(year) ? "**leap year**" : "**common year**"
    md"""
    Year **`$(year)`** is a $(verdict).

    | Rule | Divisible? |
    |:-----|:-----------|
    | `year % 4 == 0` | `$(d4)` |
    | `year % 100 == 0` | `$(d100)` |
    | `year % 400 == 0` | `$(d400)` |
    """
end

# ╔═╡ 44444444-4444-4444-8444-444444444408
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444409
begin
    @testset "Gregorian calendar rules" begin
        @test !is_leap_year(2015)
        @test is_leap_year(2016)
        @test is_leap_year(1996)
        @test !is_leap_year(1900)
        @test !is_leap_year(1800)
        @test !is_leap_year(2100)
        @test is_leap_year(2000)
        @test is_leap_year(2400)
    end

    @testset "Edge cases & input validation" begin
        @test is_leap_year(0)
        @test is_leap_year(-4)
        @test !is_leap_year(-100)
        @test is_leap_year(-400)
        @test is_leap_year(BigInt(10)^100)
        @test !is_leap_year(typemax(Int))
        @test is_leap_year(typemax(Int) - 3)
        @test_throws ArgumentError is_leap_year(true)
        @test_throws MethodError is_leap_year(2000.0)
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
