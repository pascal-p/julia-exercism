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

# ╔═╡ cccccccc-cccc-4ccc-8ccc-cccccccccc01
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ cccccccc-cccc-4ccc-8ccc-cccccccccc02
md"""
# Isogram

Determine whether a word or phrase is an **isogram** (no repeating letters, ignoring case and all non-letter characters, with full Unicode support).
"""

# ╔═╡ cccccccc-cccc-4ccc-8ccc-cccccccccc03
md"""
## Solution (`isogram.jl`)
"""

# ╔═╡ cccccccc-cccc-4ccc-8ccc-cccccccccc04
include("isogram.jl")

# ╔═╡ cccccccc-cccc-4ccc-8ccc-cccccccccc05
md"""
## Interactive Explorer
"""

# ╔═╡ cccccccc-cccc-4ccc-8ccc-cccccccccc06
@bind phrase PlutoUI.TextField((48, 1); default = "subdermatoglyphic")

# ╔═╡ cccccccc-cccc-4ccc-8ccc-cccccccccc07
begin
    letters = [lowercase(ch) for ch ∈ phrase if isletter(ch)]
    seen = Set{Char}()
    dups = Char[]
    for ch ∈ letters
        if ch ∈ seen
            ch ∉ dups && push!(dups, ch)
        else
            push!(seen, ch)
        end
    end
    result = isisogram(phrase)
    dup_summary = isempty(dups) ? "none" : join(dups, ", ")
    md"""
    - **Input:** `$(phrase)`
    - **Normalized letters (`isletter` + `lowercase`):** `$(join(letters))` (`$(length(letters))` letters)
    - **Repeated letters:** $(dup_summary)
    - **Is isogram (`isisogram`):** `$(result)`
    """
end

# ╔═╡ cccccccc-cccc-4ccc-8ccc-cccccccccc08
md"""
## Test Suite
"""

# ╔═╡ cccccccc-cccc-4ccc-8ccc-cccccccccc09
begin
    @testset "Core isogram tests" begin
        @test isisogram("")
        @test isisogram("isogram")
        @test !isisogram("eleven")
        @test isisogram("subdermatoglyphic")
        @test !isisogram("Alphabet")
        @test isisogram("thumbscrew-japingly")
        @test isisogram("Hjelmqvist-Gryb-Zock-Pfund-Wax")
        @test isisogram("Emily Jung Schwartzkopf")
        @test isisogram(""""Fix, Schwyz!", quäkt Jürgen blöd vom Paß.""")
    end

    @testset "Non-letters, Unicode duplicates, and SubString" begin
        @test isisogram("six—year—old")
        @test isisogram("a(b)(c)")
        @test isisogram("abc 2020")
        @test isisogram("a&b&c")
        @test !isisogram("Été")
        @test isisogram(SubString("subdermatoglyphic", 1, 17))
    end
end

# ╔═╡ Cell order:
# ╠═cccccccc-cccc-4ccc-8ccc-cccccccccc01
# ╟─cccccccc-cccc-4ccc-8ccc-cccccccccc02
# ╟─cccccccc-cccc-4ccc-8ccc-cccccccccc03
# ╠═cccccccc-cccc-4ccc-8ccc-cccccccccc04
# ╟─cccccccc-cccc-4ccc-8ccc-cccccccccc05
# ╠═cccccccc-cccc-4ccc-8ccc-cccccccccc06
# ╠═cccccccc-cccc-4ccc-8ccc-cccccccccc07
# ╟─cccccccc-cccc-4ccc-8ccc-cccccccccc08
# ╠═cccccccc-cccc-4ccc-8ccc-cccccccccc09
