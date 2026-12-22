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
# Armstrong Numbers

An [Armstrong number](https://en.wikipedia.org/wiki/Narcissistic_number) is a non-negative integer that equals the sum of its base-10 digits each raised to the power of the number of digits.
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`armstrong-numbers.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("armstrong-numbers.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
@bind n_input PlutoUI.TextField(default = "153")

# ╔═╡ 44444444-4444-4444-8444-444444444407
begin
    parsed = tryparse(BigInt, strip(n_input))
    if isnothing(parsed)
        md"Please enter a valid base-10 integer (e.g. `0`, `153`, `9474`, `115132219018763992565095597973971522401`)."
    elseif parsed < 0
        md"**`$(parsed)`** is **not** an Armstrong number (negative integers are excluded)."
    else
        d = ndigits(parsed)
        ds = reverse(digits(parsed))
        terms = join(["$(dig)^$(d)" for dig ∈ ds], " + ")
        total = sum(BigInt(dig)^d for dig ∈ ds)
        verdict = isarmstrong(parsed) ? "is" : "is **not**"
        op = parsed == total ? "=" : "≠"
        md"""
        **`$(parsed)`** $(verdict) an Armstrong number:

        - Digit count: `$(d)`
        - Sum: `$(terms) = $(total)` (`$(parsed) $(op) $(total)`)
        """
    end
end

# ╔═╡ 44444444-4444-4444-8444-444444444408
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444409
begin
    @testset "Core Armstrong numbers" begin
        for n ∈ [0, 1, 9, 153, 370, 371, 407, 1634, 8208, 9474, 54748, 92727, 93084]
            @test isarmstrong(n)
        end
        @test isarmstrong(115132219018763992565095597973971522401)
    end

    @testset "Non-Armstrong & edge cases" begin
        @test !isarmstrong(10)
        @test !isarmstrong(154)
        @test !isarmstrong(-153)
        @test !isarmstrong(parse(BigInt, "9"^39))
        @test_throws ArgumentError isarmstrong(true)
        @test isarmstrong(UInt8(153))
        @test isarmstrong(BigInt(153))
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
