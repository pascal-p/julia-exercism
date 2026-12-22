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
# Scrabble Score

Compute the Scrabble score for a word using a zero-allocation `NTuple{26,Int}` lookup table and optional `double_letter` / `triple_letter` bonuses.
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`scrabble-score.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("scrabble-score.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
md"""
Word: $(@bind word_input PlutoUI.TextField(; default = "cabbage"))
"""

# ╔═╡ 44444444-4444-4444-8444-444444444407
begin
    try
        total = score(word_input)
        breakdown = [
            let ix = letter_index(c)
                pts = ix > 0 ? LETTER_SCORES[ix] : 0
                "`$(c)` → $(pts)"
            end for c ∈ word_input
        ]
        if isempty(word_input)
            md"**Score for empty string:** `0`"
        else
            md"""
            **Score for `"$(word_input)"`:** `$(total)`

            Breakdown: $(join(breakdown, " · "))
            """
        end
    catch err
        md"""
        > **Invalid input:** `$(sprint(showerror, err))`
        """
    end
end

# ╔═╡ 44444444-4444-4444-8444-444444444408
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444409
begin
    @testset "Core scores" begin
        @test score("") == 0
        @test score("a") == 1
        @test score("cabbage") == 14
        @test score("OxyphenButazone") == 41
        @test score("piñata") == 7
        @test score("abcdefghijklmnopqrstuvwxyz") == 87
    end

    @testset "Edge cases & bonuses" begin
        @test score("a") isa Int
        @test score(SubString("hello world", 1, 5)) == 8
        @test score("café") == 8
        @test score("İstanbul") == 9
        @test score("ſa") == 1
        @test score("foo123!") == 6
        @test score("quirky"; double_letter = ['k']) == 27
        @test score("zoo"; triple_letter = ['Z']) == 32
        @test_throws ArgumentError score("#!@@!")
        @test_throws ArgumentError score("la petite souris, ...")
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
