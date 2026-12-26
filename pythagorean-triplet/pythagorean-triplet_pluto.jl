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

# ╔═╡ 21111111-1111-4111-8111-111111111101
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ 21111111-1111-4111-8111-111111111102
md"""
# Pythagorean Triplet

Find all Pythagorean triplets `(a, b, c)` of natural numbers satisfying `a < b < c`, `a² + b² = c²`, and `a + b + c = N`.
"""

# ╔═╡ 21111111-1111-4111-8111-111111111103
md"""
## Solution (`pythagorean-triplet.jl`)
"""

# ╔═╡ 21111111-1111-4111-8111-111111111104
include("pythagorean-triplet.jl")

# ╔═╡ 21111111-1111-4111-8111-111111111105
md"""
## Interactive Explorer
"""

# ╔═╡ 21111111-1111-4111-8111-111111111106
@bind target_n PlutoUI.NumberField(0:10_000_000; default = 840)

# ╔═╡ 21111111-1111-4111-8111-111111111107
begin
    ts = pythagorean_triplets(target_n)
    if isempty(ts)
        md"**No Pythagorean triplets** with perimeter `N = $(target_n)`."
    else
        rows = [
            "| `($(a), $(b), $(c))` | `$(a)^2 + $(b)^2 = $(c)^2` | `$(a + b + c)` |" for
            (a, b, c) ∈ ts
        ]
        md"""
        **Found $(length(ts)) Pythagorean triplet(s) for `N = $(target_n)`:**

        | `(a, b, c)` | Check | Sum |
        | :--- | :--- | ---: |
        $(join(rows, "\n"))
        """
    end
end

# ╔═╡ 21111111-1111-4111-8111-111111111108
md"""
## Test Suite
"""

# ╔═╡ 21111111-1111-4111-8111-111111111109
begin
    @testset "Core Pythagorean triplets" begin
        @test pythagorean_triplets(12) == [(3, 4, 5)]
        @test pythagorean_triplets(90) == [(9, 40, 41), (15, 36, 39)]
        @test pythagorean_triplets(108) == [(27, 36, 45)]
        @test pythagorean_triplets(1000) == [(200, 375, 425)]
        @test pythagorean_triplets(1001) == Tuple{Int,Int,Int}[]
        @test pythagorean_triplets(840) == [
            (40, 399, 401),
            (56, 390, 394),
            (105, 360, 375),
            (120, 350, 370),
            (140, 336, 364),
            (168, 315, 357),
            (210, 280, 350),
            (240, 252, 348),
        ]
        @test pythagorean_triplets(30_000) == [
            (1200, 14375, 14425),
            (1875, 14000, 14125),
            (5000, 12000, 13000),
            (6000, 11250, 12750),
            (7500, 10000, 12500),
        ]
    end

    @testset "Edge cases & large inputs" begin
        @test pythagorean_triplets(0) == Tuple{Int,Int,Int}[]
        @test pythagorean_triplets(-12) == Tuple{Int,Int,Int}[]
        @test pythagorean_triplets(1_000_000_256) ==
              [(281_250_072, 304_347_904, 414_402_280)]
        @test pythagorean_triplets(Int8(120)) isa Vector{Tuple{Int8,Int8,Int8}}
        @test to_tuple(Triplet(3, 4, 5)) == (3, 4, 5)
        @test ptriplets(1000)[2] == 158
    end
end

# ╔═╡ Cell order:
# ╠═21111111-1111-4111-8111-111111111101
# ╟─21111111-1111-4111-8111-111111111102
# ╟─21111111-1111-4111-8111-111111111103
# ╠═21111111-1111-4111-8111-111111111104
# ╟─21111111-1111-4111-8111-111111111105
# ╠═21111111-1111-4111-8111-111111111106
# ╠═21111111-1111-4111-8111-111111111107
# ╟─21111111-1111-4111-8111-111111111108
# ╠═21111111-1111-4111-8111-111111111109
