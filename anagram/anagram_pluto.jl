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
# Anagram

Given a subject word and a list of candidate words, return the unique candidates that are case-insensitive anagrams of the subject (excluding words identical to the subject ignoring case).
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`anagram.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("anagram.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
md"""
Subject: $(@bind subject_input PlutoUI.TextField(default = "listen"))

Candidates (comma-separated): $(@bind candidates_input PlutoUI.TextField((55, 1); default = "enlists, google, inlets, banana, LISTEN, tinsel, inlets"))
"""

# ╔═╡ 44444444-4444-4444-8444-444444444407
begin
    cands = filter(!isempty, strip.(split(candidates_input, ',')))
    matches = detect_anagrams(strip(subject_input), cands)
    if isempty(matches)
        md"**Result for `$(repr(strip(subject_input)))`:** no anagrams found (`$(typeof(matches))`)"
    else
        formatted = join(("`" * repr(m) * "`" for m ∈ matches), ", ")
        md"**Result for `$(repr(strip(subject_input)))`:** $(formatted)"
    end
end

# ╔═╡ 44444444-4444-4444-8444-444444444408
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444409
begin
    @testset "Core anagrams" begin
        @test detect_anagrams("diaper", ["hello", "world", "zombies", "pants"]) == String[]
        @test detect_anagrams("listen", ["enlists", "google", "inlets", "banana"]) ==
              ["inlets"]
        @test detect_anagrams("master", ["stream", "pigeon", "stream", "maters"]) ==
              ["stream", "maters"]
        @test detect_anagrams("Orchestra", ["cashregister", "Carthorse", "radishes"]) ==
              ["Carthorse"]
        @test detect_anagrams("banana", ["Banana"]) == String[]
    end

    @testset "Edge cases & errors" begin
        @test detect_anagrams("", ["", "a"]) == String[]
        @test detect_anagrams("listen", ["enlists", "google"]) isa Vector{String}
        @test detect_anagrams("café", ["face", "éfac", "CAFÉ", "féc"]) == ["éfac"]
        @test detect_anagrams("αβγ", ["γβα", "ΑΒΓ", "αβδ"]) == ["γβα"]
        @test detect_anagrams(
            SubString("xlistenx", 2, 7),
            [SubString("xinletsx", 2, 7), SubString("xgooglex", 2, 7)],
        ) == ["inlets"]
        @test detect_anagrams("İ", ["i\u0307", "i", "j"]) == String[]
        @test_throws ArgumentError detect_anagrams(1, ["aaa", "bbb"])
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
