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
# Run-Length Encoding

Lossless compression that replaces consecutive runs of identical ASCII letters or spaces with a count and a single character.
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`run-length-encoding.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("run-length-encoding.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
@bind sample_text PlutoUI.TextField(
    (80, 1);
    default = "WWWWWWWWWWWWBWWWWWWWWWWWWBBBWWWWWWWWWWWWWWWWWWWWWWWWB",
)

# ╔═╡ 44444444-4444-4444-8444-444444444407
try
    encoded = encode(sample_text)
    decoded = decode(encoded)
    ratio = isempty(sample_text) ? 1.0 : length(encoded) / length(sample_text)
    md"""
    - **Input:** `$(repr(sample_text))` ($(length(sample_text)) chars)
    - **Encoded:** `$(repr(encoded))` ($(length(encoded)) chars, ratio `$(round(ratio; digits = 2))`)
    - **Round-trip decoded:** `$(repr(decoded))` (matches: `$(decoded == sample_text)`)
    """
catch err
    md"""
    **Error (`$(typeof(err))`):** $(sprint(showerror, err))
    """
end

# ╔═╡ 44444444-4444-4444-8444-444444444408
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444409
begin
    @testset "Core encode & decode" begin
        @test encode("") == ""
        @test encode("A") == "A"
        @test encode("AABBBCCCC") == "2A3B4C"
        @test encode("WWWWWWWWWWWWBWWWWWWWWWWWWBBBWWWWWWWWWWWWWWWWWWWWWWWWB") ==
              "12WB12W3B24WB"
        @test encode("  hsqq qww  ") == "2 hs2q q2w2 "
        @test decode("12WB12W3B24WB") ==
              "WWWWWWWWWWWWBWWWWWWWWWWWWBBBWWWWWWWWWWWWWWWWWWWWWWWWB"
        @test decode("100A") == "A"^100
        @test decode(encode("zzz ZZ  zZ")) == "zzz ZZ  zZ"
    end

    @testset "AbstractString & error handling" begin
        @test encode(SubString("  AABBB  ", 3, 7)) == "2A3B"
        @test decode(SubString("  2A3B  ", 3, 6)) == "AABBB"
        @test encode(SubString("  AABBB  ", 3, 7)) isa String
        @test decode(SubString("  2A3B  ", 3, 6)) isa String
        @test_throws ArgumentError encode("é")
        @test_throws ArgumentError encode("K")
        @test_throws ArgumentError decode("XYZ2")
        @test_throws OverflowError decode("999999999999999999999A")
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
