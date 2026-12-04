### A Pluto.jl notebook ###
# v0.20.4

using Markdown
using InteractiveUtils

# This Pluto notebook uses @bind for interactivity. When running this notebook outside of Pluto, the following 'mock version' of @bind gives bound variables a default value (instead of an error).
function @bind(def, element)
    quote
        local iv = try
            Base.loaded_modules[Base.PkgId(
                Base.UUID("6e696c72-6542-2067-7265-42206c756150"),
                "AbstractPlutoDingetjes",
            )].Bonds.initial_value
        catch
            b -> missing
        end
        local el = $(esc(element))
        global $(esc(def)) = Core.applicable(Base.get, el) ? Base.get(el) : iv(el)
        el
    end
end

# ╔═╡ 22222222-2222-2222-2222-222222222201
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ 22222222-2222-2222-2222-222222222202
md"""
# Luhn

Interactive Pluto notebook for the Exercism **Luhn** checksum exercise.

Validates strings with `luhn(str)` in a single zero-allocation right-to-left pass using `Iterators.reverse(str)` and `ch - '0'`.
"""

# ╔═╡ 22222222-2222-2222-2222-222222222203
include("luhn.jl")

# ╔═╡ 22222222-2222-2222-2222-222222222204
md"""
## Interactive Explorer

Enter a number string (spaces allowed): $(@bind candidate TextField((30, 1); default = "4539 3195 0343 6467"))
"""

# ╔═╡ 22222222-2222-2222-2222-222222222205
let
    ok = luhn(candidate)
    allocs = @allocated luhn(candidate)
    md"""
    - **Input:** `$(repr(candidate))`
    - **Valid Luhn?** $(ok ? "✅ **Valid**" : "❌ **Invalid**")
    - **Allocations:** `$(allocs)` bytes
    """
end

# ╔═╡ 22222222-2222-2222-2222-222222222206
md"""
## Core Test Suite
"""

# ╔═╡ 22222222-2222-2222-2222-222222222207
@testset "Luhn Core Checks" begin
    @test !luhn("1")
    @test !luhn("0")
    @test !luhn(" 0")
    @test !luhn("046 454 287")
    @test !luhn("046a 454 286")
    @test !luhn("055-444-285")
    @test !luhn("０５９")
    @test luhn("046 454 286")
    @test luhn("4539 3195 0343 6467")
    @test luhn("0000 0")
    @test luhn(SubString("xx059yy", 3, 5))
end

# ╔═╡ Cell order:
# ╟─22222222-2222-2222-2222-222222222202
# ╠═22222222-2222-2222-2222-222222222201
# ╠═22222222-2222-2222-2222-222222222203
# ╟─22222222-2222-2222-2222-222222222204
# ╟─22222222-2222-2222-2222-222222222205
# ╟─22222222-2222-2222-2222-222222222206
# ╠═22222222-2222-2222-2222-222222222207
