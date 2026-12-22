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
# Triangle

Determine whether three side lengths form an **equilateral**, **isosceles**, or **scalene** triangle.
All sides must be finite and strictly positive, and satisfy the triangle inequality `a + b ≥ c` (degenerate triangles where `a + b == c` are treated as valid).
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`triangle.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("triangle.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
md"""
- Side **a**: $(@bind side_a PlutoUI.Slider(-2:0.5:10; default = 3.0, show_value = true))
- Side **b**: $(@bind side_b PlutoUI.Slider(-2:0.5:10; default = 4.0, show_value = true))
- Side **c**: $(@bind side_c PlutoUI.Slider(-2:0.5:10; default = 5.0, show_value = true))
"""

# ╔═╡ 44444444-4444-4444-8444-444444444407
begin
    sides = (side_a, side_b, side_c)
    eq = is_equilateral(sides)
    iso = is_isosceles(sides)
    sca = is_scalene(sides)
    sorted_s = sort(collect(sides))
    valid = _is_valid_triangle(side_a, side_b, side_c)
    degenerate = valid && (sorted_s[1] == sorted_s[3] - sorted_s[2])
    md"""
    **Sides:** `$(sides)`

    | Property | Result |
    | :--- | :--- |
    | Valid triangle | `$(valid)` |
    | Degenerate (`a + b == c`) | `$(degenerate)` |
    | `is_equilateral` | `$(eq)` |
    | `is_isosceles` | `$(iso)` |
    | `is_scalene` | `$(sca)` |
    """
end

# ╔═╡ 44444444-4444-4444-8444-444444444408
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444409
begin
    @testset "Core classification" begin
        @test is_equilateral([2, 2, 2])
        @test is_equilateral([0.5, 0.5, 0.5])
        @test !is_equilateral([2, 3, 2])
        @test !is_equilateral([0, 0, 0])

        @test is_isosceles([3, 4, 4])
        @test is_isosceles([4, 4, 4])
        @test !is_isosceles([2, 3, 4])
        @test !is_isosceles([1, 1, 3])
        @test !is_isosceles([0, 2, 2])

        @test is_scalene([5, 4, 6])
        @test !is_scalene([3, 4, 4])
        @test !is_scalene([7, 3, 2])
    end

    @testset "Edge cases" begin
        M = typemax(Int)
        @test is_equilateral([M, M, M])
        @test is_isosceles([M, M, 1])
        @test is_scalene([M, M - 1, M - 2])
        @test is_isosceles([1, 1, 2])
        @test is_scalene([1, 2, 3])
        @test !is_equilateral([NaN, NaN, NaN])
        @test !is_equilateral([Inf, Inf, Inf])
        @test is_isosceles((3, 4.0, 4))
        @test_throws ArgumentError is_equilateral([1, 2])
        @test_throws ArgumentError is_equilateral([true, true, true])
    end
end

# ╔═╡ Cell order:
# ╠═44444444-4444-4444-8444-444444444401
# ╟─44444444-4444-4444-8444-444444444402
# ╟─44444444-4444-4444-8444-444444444403
# ╠═44444444-4444-4444-8444-444444444404
# ╟─44444444-4444-4444-8444-444444444405
# ╟─44444444-4444-4444-8444-444444444406
# ╠═44444444-4444-4444-8444-444444444407
# ╟─44444444-4444-4444-8444-444444444408
# ╠═44444444-4444-4444-8444-444444444409
