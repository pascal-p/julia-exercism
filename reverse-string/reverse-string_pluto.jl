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
# Reverse String

Reverse a string while preserving Unicode grapheme clusters (combining diacritics, skin-tone modifiers, ZWJ emoji sequences, and regional flags).
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`reverse-string.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("reverse-string.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
@bind input_str PlutoUI.TextField((40, 1); default = "hi 👋🏾")

# ╔═╡ 44444444-4444-4444-8444-444444444407
begin
    reversed = myreverse(input_str)
    gs = collect(graphemes(input_str))
    md"""
    - **Input:** `$(repr(input_str))` ($(length(gs)) grapheme cluster(s))
    - **Reversed:** `$(repr(reversed))`
    - **Graphemes (reversed):** $(join(["`$(g)`" for g ∈ reverse(gs)], " · "))
    """
end

# ╔═╡ 44444444-4444-4444-8444-444444444408
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444409
begin
    @testset "Core strings" begin
        @test myreverse("") == ""
        @test myreverse("") isa String
        @test myreverse("robot") == "tobor"
        @test myreverse("Ramen") == "nemaR"
        @test myreverse("I'm hungry!") == "!yrgnuh m'I"
        @test myreverse("racecar") == "racecar"
        @test myreverse("drawer") == "reward"
        @test myreverse(myreverse("gift")) == "gift"
    end

    @testset "Unicode & graphemes" begin
        @test myreverse("café") == "éfac"
        @test myreverse("日本語") == "語本日"
        @test myreverse("as⃝df̅") == "f̅ds⃝a"
        @test myreverse("hi 👋🏾") == "👋🏾 ih"
        @test myreverse("e\u0301a") == "ae\u0301"
        @test myreverse("👨\u200d👩\u200d👧\u200d👦a") == "a👨\u200d👩\u200d👧\u200d👦"
        @test myreverse("🇫🇷🇺🇸") == "🇺🇸🇫🇷"
        @test myreverse(SubString("hello world", 1, 5)) == "olleh"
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
