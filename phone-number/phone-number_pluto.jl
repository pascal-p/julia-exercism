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
# Phone Number

Clean up user-entered North American Numbering Plan (NANP) phone numbers into a 10-digit string `(NXX)-NXX-XXXX` (where `N ∈ 2:9` and `X ∈ 0:9`), or return `nothing` when invalid.
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`phone-number.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("phone-number.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
@bind raw_number PlutoUI.TextField(default = "+1 (613)-995-0253")

# ╔═╡ 44444444-4444-4444-8444-444444444407
begin
    cleaned = clean(raw_number)
    if cleaned === nothing
        md"**Input:** `$(repr(raw_number))` → **invalid** (`nothing`)"
    else
        area, exchange, subscriber = cleaned[1:3], cleaned[4:6], cleaned[7:10]
        md"""
        **Input:** `$(repr(raw_number))` → **`"$(cleaned)"`**

        - Area code: `$(area)`
        - Exchange code: `$(exchange)`
        - Subscriber number: `$(subscriber)`
        """
    end
end

# ╔═╡ 44444444-4444-4444-8444-444444444408
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444409
begin
    @testset "Valid NANP numbers" begin
        for num ∈ (
            "(223) 456-7890",
            "223.456.7890",
            "12234567890",
            "+1 (223) 456-7890",
            "   +1 ( 223) 456-7890",
        )
            @test clean(num) == "2234567890"
        end
        @test clean("+1 (613)-995-0253") == "6139950253"
    end

    @testset "Invalid & edge cases" begin
        for num ∈ (
            "",
            "123456789",
            "22234567890",
            "+(223) 456-7890",
            "(223 456-7890",
            "223) 456-7890",
            "((223)) 456-7890",
            "(023) 456-7890",
            "(223) 156-7890",
            "٢23-456-7890",
        )
            @test clean(num) === nothing
        end
        @test clean(SubString("call (223) 456-7890 now", 6, 19)) == "2234567890"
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
