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
# Trinary

Convert a trinary (base-3) string to its decimal `Int` equivalent using Horner's method, returning `0` for invalid inputs.
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`trinary.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("trinary.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
@bind trinary_input PlutoUI.TextField(; default = "102012")

# ╔═╡ 44444444-4444-4444-8444-444444444407
begin
    if isempty(trinary_input) || !all(ch -> '0' ≤ ch ≤ '2', trinary_input)
        md"**`$(repr(trinary_input))`** → `0` *(empty or invalid trinary input)*"
    else
        try
            val = trinary_to_decimal(trinary_input)
            digits = collect(trinary_input)
            n = length(digits)
            terms = ["$(ch)*3^$(n - ix)" for (ix, ch) ∈ enumerate(digits)]
            md"""
            **`$(repr(trinary_input))` → `$(val)`**

            ```text
            $(join(terms, " + ")) = $(val)
            ```
            """
        catch err
            err isa OverflowError ?
            md"**`$(repr(trinary_input))`** → `OverflowError` *(exceeds `typemax(Int)`)*" :
            rethrow()
        end
    end
end

# ╔═╡ 44444444-4444-4444-8444-444444444408
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444409
begin
    @testset "Valid trinary strings" begin
        @test trinary_to_decimal("0") == 0
        @test trinary_to_decimal("1") == 1
        @test trinary_to_decimal("2") == 2
        @test trinary_to_decimal("102012") == 302
        @test trinary_to_decimal("000222") == 26
        @test trinary_to_decimal("1122000120") == 32091
        @test trinary_to_decimal(SubString("xx102012yy", 3, 8)) == 302
    end

    @testset "Invalid & edge cases" begin
        @test trinary_to_decimal("") == 0
        @test trinary_to_decimal(" 10") == 0
        @test trinary_to_decimal("0 1") == 0
        @test trinary_to_decimal("1234") == 0
        @test trinary_to_decimal("-112") == 0
        @test trinary_to_decimal("+112") == 0
        @test trinary_to_decimal("1é") == 0
        @test trinary_to_decimal("carrot") == 0
        @test trinary_to_decimal('2') === 2
        @test trinary_to_decimal("102012") isa Int
        @test_throws OverflowError trinary_to_decimal(
            "2021110011022210012102010021220101220222",
        )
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
