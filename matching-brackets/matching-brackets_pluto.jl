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

# ╔═╡ b7ac0001-0001-4000-8000-000000000001
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ b7ac0001-0001-4000-8000-000000000002
md"""
# Matching Brackets

Verify that all brackets `[]`, braces `{}`, and parentheses `()` in a string are properly matched and nested, ignoring all other characters.
"""

# ╔═╡ b7ac0001-0001-4000-8000-000000000003
md"""
## Solution (`matching-brackets.jl`)
"""

# ╔═╡ b7ac0001-0001-4000-8000-000000000004
include("matching-brackets.jl")

# ╔═╡ b7ac0001-0001-4000-8000-000000000005
md"""
## Interactive Explorer
"""

# ╔═╡ b7ac0001-0001-4000-8000-000000000006
@bind expr PlutoUI.TextField((70, 2); default = "([{}({}[])])")

# ╔═╡ b7ac0001-0001-4000-8000-000000000007
begin
    matched = matching_brackets(expr)
    brackets_only = join(ch for ch ∈ expr if ch ∈ "()[]{}")
    status = matched ? "Matched (`true`)" : "Unmatched (`false`)"
    md"""
    - **Input:** `$(repr(expr))`
    - **Brackets extracted:** `$(repr(brackets_only))`
    - **Result:** **$(status)**
    """
end

# ╔═╡ b7ac0001-0001-4000-8000-000000000008
md"""
## Test Suite
"""

# ╔═╡ b7ac0001-0001-4000-8000-000000000009
begin
    @testset "Core matching" begin
        @test matching_brackets("")
        @test matching_brackets("[]")
        @test matching_brackets("{[]}")
        @test matching_brackets("([{}({}[])])")
        @test matching_brackets("(((185 + 223.85) * 15) - 543)/2")
        @test !matching_brackets("[[")
        @test !matching_brackets("}{")
        @test !matching_brackets("{]")
        @test !matching_brackets("[({]})")
    end

    @testset "Edge cases" begin
        @test matching_brackets("(" ^ 25 * ")" ^ 25)
        @test matching_brackets("([{" ^ 500 * "}])" ^ 500)
        @test !matching_brackets("(" ^ 25 * ")" ^ 24)
        @test matching_brackets(SubString("x([{}])y", 2, 7))
        @test matching_brackets("λ(α + [β × {γ}])")
        @test !matching_brackets("λ(α + [β)]")
    end
end

# ╔═╡ Cell order:
# ╠═b7ac0001-0001-4000-8000-000000000001
# ╟─b7ac0001-0001-4000-8000-000000000002
# ╟─b7ac0001-0001-4000-8000-000000000003
# ╠═b7ac0001-0001-4000-8000-000000000004
# ╟─b7ac0001-0001-4000-8000-000000000005
# ╠═b7ac0001-0001-4000-8000-000000000006
# ╠═b7ac0001-0001-4000-8000-000000000007
# ╟─b7ac0001-0001-4000-8000-000000000008
# ╠═b7ac0001-0001-4000-8000-000000000009
