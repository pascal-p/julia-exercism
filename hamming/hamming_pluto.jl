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

# ╔═╡ bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb01
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb02
md"""
# Hamming

Calculate the **Hamming distance** between two equal-length DNA strands `s₁` and `s₂` — the number of positions at which their corresponding symbols differ.
"""

# ╔═╡ bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb03
md"""
## Solution (`hamming.jl`)
"""

# ╔═╡ bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb04
include("hamming.jl")

# ╔═╡ bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb05
md"""
## Interactive Explorer
"""

# ╔═╡ bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb06
@bind strand_1 PlutoUI.TextField((36, 1); default = "GAGCCTACTAACGGGAT")

# ╔═╡ bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb07
@bind strand_2 PlutoUI.TextField((36, 1); default = "CATCGTAATGACGGCCT")

# ╔═╡ bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb08
begin
    try
        d = distance(strand_1, strand_2)
        markers = join(c₁ ≠ c₂ ? '^' : ' ' for (c₁, c₂) ∈ zip(strand_1, strand_2))
        md"""
        - **Hamming distance:** `$(d)`

        ```text
        $(strand_1)
        $(strand_2)
        $(markers)
        ```
        """
    catch e
        md"**Error:** `$(e)`"
    end
end

# ╔═╡ bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb09
md"""
## Test Suite
"""

# ╔═╡ bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb10
begin
    @testset "Core Hamming distance tests" begin
        @test distance("", "") == 0
        @test distance("A", "A") == 0
        @test distance("A", "G") == 1
        @test distance("GAGCCTACTAACGGGAT", "CATCGTAATGACGGCCT") == 7
        @test distance("GGACGGATTCTG", "AGGACGGATTCT") == 9
    end

    @testset "SubString, UTF-8, and error handling" begin
        s₁, s₂ = split("GAGCCTACTAACGGGAT,CATCGTAATGACGGCCT", ',')
        @test distance(s₁, s₂) == 7
        @test distance(SubString("TAG", 1, 3), "GAT") == 2
        @test distance("éàü", "éáü") == 1
        @test_throws ArgumentError distance("AATG", "AAA")
        @test_throws ArgumentError distance("", "A")
    end
end

# ╔═╡ Cell order:
# ╠═bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb01
# ╟─bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb02
# ╟─bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb03
# ╠═bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb04
# ╟─bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb05
# ╠═bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb06
# ╠═bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb07
# ╠═bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb08
# ╟─bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb09
# ╠═bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb10
