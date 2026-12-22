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
# Grains

Calculate the number of grains of wheat on a chessboard where square 1 has 1 grain and each subsequent square doubles.
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`grains.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("grains.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
@bind sq PlutoUI.Slider(1:64; default = 8, show_value = true)

# ╔═╡ 44444444-4444-4444-8444-444444444407
begin
    g = on_square(sq)
    tot = total_after(sq)
    md"""
    - **Square `$(sq)`:** `$(Int128(g))` grains (`2^$(sq - 1)`)
    - **Total after square `$(sq)`:** `$(Int128(tot))` grains (`2^$(sq) - 1`)
    - **Share of full board:** `$(round(100 * Float64(tot) / Float64(typemax(UInt64)); sigdigits = 4))%`
    """
end

# ╔═╡ 44444444-4444-4444-8444-444444444408
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444409
begin
    @testset "Beginning squares" begin
        @test on_square(1) == 1
        @test on_square(2) == 2
        @test on_square(3) == 4
        @test on_square(4) == 8
        @test on_square(16) == 32768
        @test on_square(32) == 2147483648
        @test total_after(1) == 1
        @test total_after(3) == on_square(1) + on_square(2) + on_square(3)
    end

    @testset "Ending squares & edge cases" begin
        @test on_square(64) == UInt64(1) << 63
        @test total_after(64) == typemax(UInt64)
        @test on_square(UInt8(64)) == UInt64(1) << 63
        @test total_after(BigInt(64)) == UInt128(2)^64 - 1
        @test_throws DomainError on_square(0)
        @test_throws DomainError on_square(65)
        @test_throws ArgumentError on_square(true)
        @test_throws ArgumentError total_after(false)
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
