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

# ╔═╡ 11111111-1111-4111-8111-111111111101
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ 11111111-1111-4111-8111-111111111102
md"""
# Palindrome Products

Find the **smallest** and **largest** palindromic numbers that are products of two factors in a given range `[min_factor, max_factor]`, together with all factor pairs `(x, y)` with `x ≤ y`.
"""

# ╔═╡ 11111111-1111-4111-8111-111111111103
md"""
## Solution (`palindrome_products.jl`)
"""

# ╔═╡ 11111111-1111-4111-8111-111111111104
include("palindrome_products.jl")

# ╔═╡ 11111111-1111-4111-8111-111111111105
md"""
## Interactive Explorer
"""

# ╔═╡ 11111111-1111-4111-8111-111111111106
@bind min_f PlutoUI.NumberField(0:9999; default = 10)

# ╔═╡ 11111111-1111-4111-8111-111111111107
@bind max_f PlutoUI.NumberField(0:9999; default = 99)

# ╔═╡ 11111111-1111-4111-8111-111111111108
begin
    try
        s = smallest(; min_factor = min_f, max_factor = max_f)
        l = largest(; min_factor = min_f, max_factor = max_f)
        md"""
        - **Range:** `[$(min_f), $(max_f)]`
        - **Smallest (`smallest`):** `$(s)`
        - **Largest (`largest`):** `$(l)`
        """
    catch e
        md"**Error:** `$(e)`"
    end
end

# ╔═╡ 11111111-1111-4111-8111-111111111109
md"""
## Test Suite
"""

# ╔═╡ 11111111-1111-4111-8111-111111111110
begin
    @testset "Core palindrome products" begin
        @test smallest() == (1, [(1, 1)])
        @test largest() == (9, [(1, 9), (3, 3)])
        @test smallest(; min_factor = 10, max_factor = 99) == (121, [(11, 11)])
        @test largest(; min_factor = 10, max_factor = 99) == (9009, [(91, 99)])
        @test smallest(; min_factor = 1000, max_factor = 9999) ==
              (1_002_001, [(1001, 1001)])
        @test largest(; min_factor = 1000, max_factor = 9999) ==
              (99_000_099, [(9901, 9999)])
    end

    @testset "Edge cases & validation" begin
        @test smallest(; min_factor = 11, max_factor = 11) == (121, [(11, 11)])
        @test largest(; min_factor = 11, max_factor = 11) == (121, [(11, 11)])
        @test largest(; min_factor = Int32(10), max_factor = 99) == (9009, [(91, 99)])
        @test smallest(; min_factor = 1002, max_factor = 1003) === nothing
        @test largest(; min_factor = 15, max_factor = 15) === nothing
        @test_throws ArgumentError smallest(; min_factor = 10_000, max_factor = 1)
    end
end

# ╔═╡ Cell order:
# ╠═11111111-1111-4111-8111-111111111101
# ╟─11111111-1111-4111-8111-111111111102
# ╟─11111111-1111-4111-8111-111111111103
# ╠═11111111-1111-4111-8111-111111111104
# ╟─11111111-1111-4111-8111-111111111105
# ╠═11111111-1111-4111-8111-111111111106
# ╠═11111111-1111-4111-8111-111111111107
# ╠═11111111-1111-4111-8111-111111111108
# ╟─11111111-1111-4111-8111-111111111109
# ╠═11111111-1111-4111-8111-111111111110
