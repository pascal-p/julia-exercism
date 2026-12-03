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

# ╔═╡ 11111111-1111-1111-1111-111111111101
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ 11111111-1111-1111-1111-111111111102
md"""
# Rational Numbers

Interactive Pluto notebook for the Exercism **Rational Numbers** exercise.

A rational number $r = a / b$ ($b \neq 0$) is always stored in lowest terms with a positive denominator.
This implementation (`RationalNumber{T<:Integer} <: Real`) supports overflow-safe arithmetic via `Base.Checked` + `widen`, exact comparisons, mixed-type promotion/conversion, and the `⊘` (`\oslash`) constructor operator (avoiding type piracy on `Base.://`).
"""

# ╔═╡ 11111111-1111-1111-1111-111111111103
include("rational-numbers.jl")

# ╔═╡ 11111111-1111-1111-1111-111111111104
md"""
## Interactive Explorer

Adjust $r_1 = a_1 \oslash b_1$, $r_2 = a_2 \oslash b_2$, and integer exponent $n$:
"""

# ╔═╡ 11111111-1111-1111-1111-111111111105
begin
    md"""
    - **Numerator $a_1$:** $(@bind a₁ NumberField(-100:100; default = 2))
    - **Denominator $b_1$:** $(@bind b₁ NumberField(-100:100; default = 4))
    - **Numerator $a_2$:** $(@bind a₂ NumberField(-100:100; default = -3))
    - **Denominator $b_2$:** $(@bind b₂ NumberField(-100:100; default = 6))
    - **Exponent $n$:** $(@bind n_exp Slider(-5:5; default = -2, show_value = true))
    """
end

# ╔═╡ 11111111-1111-1111-1111-111111111106
let
    if iszero(b₁) || iszero(b₂)
        md"⚠️ **Denominator cannot be 0** — choose non-zero values for $b_1$ and $b_2$."
    else
        r₁ = a₁ ⊘ b₁
        r₂ = a₂ ⊘ b₂
        div_str = iszero(r₂) ? "undefined (division by 0)" : string(r₁ / r₂)
        pow_str = try
            string(r₁^n_exp)
        catch e
            "undefined ($(sprint(showerror, e)))"
        end
        cmp_str = r₁ < r₂ ? "<" : (r₁ > r₂ ? ">" : "==")

        md"""
        | Operation | Result | Float64 approx |
        | :--- | :--- | :--- |
        | $r_1$ (reduced) | `$(r₁)` | `$(round(convert(Float64, r₁); digits = 6))` |
        | $r_2$ (reduced) | `$(r₂)` | `$(round(convert(Float64, r₂); digits = 6))` |
        | $r_1 + r_2$ | `$(r₁ + r₂)` | `$(round(convert(Float64, r₁ + r₂); digits = 6))` |
        | $r_1 - r_2$ | `$(r₁ - r₂)` | `$(round(convert(Float64, r₁ - r₂); digits = 6))` |
        | $r_1 \times r_2$ | `$(r₁ * r₂)` | `$(round(convert(Float64, r₁ * r₂); digits = 6))` |
        | $r_1 / r_2$ | `$(div_str)` | — |
        | $|r_1|$ | `$(abs(r₁))` | `$(round(convert(Float64, abs(r₁)); digits = 6))` |
        | $r_1^{$(n_exp)}$ | `$(pow_str)` | — |
        | Comparison | `$(r₁) $(cmp_str) $(r₂)` | — |
        """
    end
end

# ╔═╡ 11111111-1111-1111-1111-111111111107
md"""
## Core Test Suite
"""

# ╔═╡ 11111111-1111-1111-1111-111111111108
@testset "Rational Numbers Core Checks" begin
    @test RationalNumber <: Real
    @test_throws ArgumentError RationalNumber(0, 0)
    @test (1 // 2) isa Base.Rational

    @testset "Reduction & Identity" begin
        @test zero(RationalNumber{Int8}) === RationalNumber(Int8(0), Int8(1))
        @test one(RationalNumber{UInt}) === RationalNumber(UInt(1), UInt(1))
        @test RationalNumber(2, 4) == 1 ⊘ 2
        @test RationalNumber(3, -9) == -1 ⊘ 3
        @test RationalNumber(0, 6) == 0 ⊘ 1
        @test Base.numerator(RationalNumber(-4, 6)) == -2
        @test Base.denominator(RationalNumber(-4, 6)) == 3
    end

    @testset "Arithmetic & Overflow Safety" begin
        @test (1 ⊘ 2) + (2 ⊘ 3) == 7 ⊘ 6
        @test (1 ⊘ 2) - (2 ⊘ 3) == -1 ⊘ 6
        @test (1 ⊘ 2) * (2 ⊘ 3) == 1 ⊘ 3
        @test (1 ⊘ 2) / (2 ⊘ 3) == 3 ⊘ 4
        @test (1 ⊘ 2) / 2 == 1 ⊘ 4
        @test RationalNumber(typemax(Int64), 1) > RationalNumber(1, 2)
        @test RationalNumber(typemax(Int64), 1) / RationalNumber(1, 2) ==
              RationalNumber(Int128(typemax(Int64)) * 2, Int128(1))
    end

    @testset "Exponentiation & Float Interop" begin
        let n = -3
            @test (1 ⊘ 2)^n == 8 ⊘ 1
            @test (-1 ⊘ 2)^n == -8 ⊘ 1
        end
        @test 8^(4 ⊘ 3) ≈ 16.0
        @test (1 ⊘ 2) == 0.5
        @test abs(-1 ⊘ 2) == 1 ⊘ 2
    end
end

# ╔═╡ Cell order:
# ╟─11111111-1111-1111-1111-111111111102
# ╠═11111111-1111-1111-1111-111111111101
# ╠═11111111-1111-1111-1111-111111111103
# ╟─11111111-1111-1111-1111-111111111104
# ╠═11111111-1111-1111-1111-111111111105
# ╟─11111111-1111-1111-1111-111111111106
# ╟─11111111-1111-1111-1111-111111111107
# ╠═11111111-1111-1111-1111-111111111108
