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

# ╔═╡ 33333333-3333-4333-8333-333333333301
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ 33333333-3333-4333-8333-333333333302
md"""
# Pascal's Triangle

Compute Pascal's triangle up to a given number of rows, where each interior entry is the sum of the two entries directly above it.
"""

# ╔═╡ 33333333-3333-4333-8333-333333333303
md"""
## Solution (`pascals-triangle.jl`)
"""

# ╔═╡ 33333333-3333-4333-8333-333333333304
include("pascals-triangle.jl")

# ╔═╡ 33333333-3333-4333-8333-333333333305
md"""
## Interactive Explorer
"""

# ╔═╡ 33333333-3333-4333-8333-333333333306
@bind n_rows PlutoUI.Slider(0:15; default = 6, show_value = true)

# ╔═╡ 33333333-3333-4333-8333-333333333307
begin
    tri = triangle(n_rows)
    if isempty(tri)
        md"**`0` rows:** empty `Vector{Vector{Int}}`"
    else
        row_strs = [join(row, " ") for row ∈ tri]
        max_w = length(last(row_strs))
        centered = [" "^((max_w - length(s)) ÷ 2) * s for s ∈ row_strs]
        md"""
        **Pascal's triangle (`$(n_rows)` row(s)):**

        ```text
        $(join(centered, "\n"))
        ```
        """
    end
end

# ╔═╡ 33333333-3333-4333-8333-333333333308
md"""
## Test Suite
"""

# ╔═╡ 33333333-3333-4333-8333-333333333309
begin
    @testset "Core rows" begin
        rows = [[1], [1, 1], [1, 2, 1], [1, 3, 3, 1], [1, 4, 6, 4, 1]]
        for jx ∈ eachindex(rows)
            @test triangle(jx) == rows[1:jx]
        end
    end

    @testset "Special & edge cases" begin
        @test triangle(0) == Vector{Int}[]
        @test triangle(0) isa Vector{Vector{Int}}
        @test triangle(5) isa Vector{Vector{Int}}
        @test_throws DomainError triangle(-1)
        @test_throws ArgumentError triangle(true)
        @test_throws OverflowError triangle(68)
        t70 = triangle(BigInt(70))
        @test t70 isa Vector{Vector{BigInt}}
        @test t70[70][35] == binomial(BigInt(69), 34)
    end
end

# ╔═╡ Cell order:
# ╠═33333333-3333-4333-8333-333333333301
# ╟─33333333-3333-4333-8333-333333333302
# ╟─33333333-3333-4333-8333-333333333303
# ╠═33333333-3333-4333-8333-333333333304
# ╟─33333333-3333-4333-8333-333333333305
# ╠═33333333-3333-4333-8333-333333333306
# ╠═33333333-3333-4333-8333-333333333307
# ╟─33333333-3333-4333-8333-333333333308
# ╠═33333333-3333-4333-8333-333333333309
