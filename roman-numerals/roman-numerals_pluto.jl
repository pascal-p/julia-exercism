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
# Roman Numerals

Convert integers in `1:3999` to standard Roman numerals using a 13-entry descending `NTuple` of `(value, symbol)` pairs (including all six subtractive pairs `CM`, `CD`, `XC`, `XL`, `IX`, `IV`) and `divrem` into an `IOBuffer`.
"""

# ╔═╡ bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb03
md"""
## Solution (`roman-numerals.jl`)
"""

# ╔═╡ bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb04
include("roman-numerals.jl")

# ╔═╡ bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb05
md"""
## Interactive Explorer
"""

# ╔═╡ bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb06
@bind n_input PlutoUI.Slider(1:3999; default = 1990, show_value = true)

# ╔═╡ bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb07
begin
    result = to_roman(n_input)
    md"""
    - **Arabic:** `$(n_input)`
    - **Roman:** `$(result)`
    """
end

# ╔═╡ bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb08
md"""
## Test Suite
"""

# ╔═╡ bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb09
begin
    @testset "to_roman" begin
        @test to_roman(1) == "I"
        @test to_roman(4) == "IV"
        @test to_roman(9) == "IX"
        @test to_roman(42) == "XLII"
        @test to_roman(1990) == "MCMXC"
        @test to_roman(2008) == "MMVIII"
        @test to_roman(3000) == "MMM"
        @test to_roman(3888) == "MMMDCCCLXXXVIII"
        @test to_roman(3999) == "MMMCMXCIX"
        @test to_roman(Int32(1990)) == "MCMXC"
        @test to_roman(UInt8(42)) == "XLII"
        @test to_roman(BigInt(2008)) == "MMVIII"
        @test_throws ErrorException to_roman(0)
        @test_throws ErrorException to_roman(-2017)
        @test_throws ErrorException to_roman(4000)
        @test_throws MethodError to_roman(1.5)
        @test_throws ArgumentError to_roman(true)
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
# ╟─bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb08
# ╠═bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbb09
