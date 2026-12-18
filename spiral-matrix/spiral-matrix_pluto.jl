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

# ╔═╡ 22222222-2222-4222-8222-222222222201
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ 22222222-2222-4222-8222-222222222202
md"""
# Spiral Matrix

Generate an $n \times n$ matrix filled with $1 \dots n^2$ in an inward, clockwise spiral starting from the top-left corner.
"""

# ╔═╡ 22222222-2222-4222-8222-222222222203
md"""
## Solution (`spiral-matrix.jl`)
"""

# ╔═╡ 22222222-2222-4222-8222-222222222204
include("spiral-matrix.jl")

# ╔═╡ 22222222-2222-4222-8222-222222222205
md"""
## Interactive Explorer
"""

# ╔═╡ 22222222-2222-4222-8222-222222222206
@bind n_size PlutoUI.Slider(0:12; default = 5, show_value = true)

# ╔═╡ 22222222-2222-4222-8222-222222222207
begin
    mx = spiral_matrix(n_size)
    if isempty(mx)
        md"**Size `0 × 0`:** empty `Matrix{Int}`"
    else
        w = ndigits(n_size^2)
        rows_txt =
            join((join((lpad(mx[r, c], w) for c ∈ 1:n_size), " ") for r ∈ 1:n_size), "\n")
        md"""
        **Spiral matrix of size `$(n_size) × $(n_size)`:**

        ```text
        $(rows_txt)
        ```
        """
    end
end

# ╔═╡ 22222222-2222-4222-8222-222222222208
md"""
## Test Suite
"""

# ╔═╡ 22222222-2222-4222-8222-222222222209
begin
    @testset "Core spiral matrices" begin
        @test spiral_matrix(0) == Matrix{Int}(undef, 0, 0)
        @test spiral_matrix(1) == reshape([1], (1, 1))
        @test spiral_matrix(2) == [1 2; 4 3]
        @test spiral_matrix(3) == [1 2 3; 8 9 4; 7 6 5]
        @test spiral_matrix(4) == [1 2 3 4; 12 13 14 5; 11 16 15 6; 10 9 8 7]
    end

    @testset "Integer types & validation" begin
        @test spiral_matrix(UInt8(3)) == [1 2 3; 8 9 4; 7 6 5]
        @test spiral_matrix(BigInt(3)) == [1 2 3; 8 9 4; 7 6 5]
        @test spiral_matrix(false) == Matrix{Int}(undef, 0, 0)
        @test spiral_matrix(true) == reshape([1], (1, 1))
        @test_throws ArgumentError spiral_matrix(-10)
        @test_throws ArgumentError spiral_matrix(1.0)
        @test_throws ArgumentError spiral_matrix("abc")
    end
end

# ╔═╡ Cell order:
# ╠═22222222-2222-4222-8222-222222222201
# ╟─22222222-2222-4222-8222-222222222202
# ╟─22222222-2222-4222-8222-222222222203
# ╠═22222222-2222-4222-8222-222222222204
# ╟─22222222-2222-4222-8222-222222222205
# ╠═22222222-2222-4222-8222-222222222206
# ╠═22222222-2222-4222-8222-222222222207
# ╟─22222222-2222-4222-8222-222222222208
# ╠═22222222-2222-4222-8222-222222222209
