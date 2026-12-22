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
# Darts

Compute the points earned for a single dart toss landing at Cartesian coordinates `(x, y)` on concentric circles of radius `1` (10 pts), `5` (5 pts), and `10` (1 pt).
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`darts.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("darts.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
@bind x_coord PlutoUI.Slider(-12.0:0.1:12.0; default = 3.0, show_value = true)

# ╔═╡ 44444444-4444-4444-8444-444444444407
@bind y_coord PlutoUI.Slider(-12.0:0.1:12.0; default = 4.0, show_value = true)

# ╔═╡ 44444444-4444-4444-8444-444444444408
begin
    r = hypot(x_coord, y_coord)
    pts = score(x_coord, y_coord)
    zone = if pts == 10
        "Inner circle (bullseye)"
    elseif pts == 5
        "Middle circle"
    elseif pts == 1
        "Outer circle"
    else
        "Outside target"
    end
    md"""
    **Coordinates:** `($(x_coord), $(y_coord))`

    **Distance from center:** `$(round(r; digits = 4))`

    **Zone:** $(zone) — **Score: `$(pts)` point(s)**
    """
end

# ╔═╡ 44444444-4444-4444-8444-444444444409
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444410
begin
    @testset "Ring boundaries" begin
        @test score(0, 0) == 10
        @test score(0, -1) == 10
        @test score(-5, 0) == 5
        @test score(3, 4) == 5
        @test score(0, 10) == 1
        @test score(6, 8) == 1
        @test score(-9, 9) == 0
    end

    @testset "Edge cases" begin
        @test score(10^10, 0) == 0
        @test score(typemax(Int64), 0) == 0
        @test score(1e200, 0.0) == 0
        @test score(NaN, 0) == 0
        @test score(Inf, 0) == 0
        @test score(3 // 5, 4 // 5) == 10
        @test_throws DomainError score(1 + 2im, 0)
        @test_throws DomainError score("bar", "foo")
        @test_throws ArgumentError score(true, false)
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
# ╠═44444444-4444-4444-8444-444444444408
# ╟─44444444-4444-4444-8444-444444444409
# ╠═44444444-4444-4444-8444-444444444410
