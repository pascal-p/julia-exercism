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
# ETL

Transform a legacy Scrabble scoring table (`score => letters`) into a flat, lowercased lookup table (`letter => score`).
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`etl.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("etl.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
@bind preset PlutoUI.Select(
    ["English Scrabble", "Simple example", "Unicode & mixed case", "Empty table"];
    default = "English Scrabble",
)

# ╔═╡ 44444444-4444-4444-8444-444444444407
@bind sample_word PlutoUI.TextField(; default = "Scrabble")

# ╔═╡ 44444444-4444-4444-8444-444444444408
begin
    legacy_table = Dict(
        "English Scrabble" => Dict(
            1 => ['A', 'E', 'I', 'O', 'U', 'L', 'N', 'R', 'S', 'T'],
            2 => ['D', 'G'],
            3 => ['B', 'C', 'M', 'P'],
            4 => ['F', 'H', 'V', 'W', 'Y'],
            5 => ['K'],
            8 => ['J', 'X'],
            10 => ['Q', 'Z'],
        ),
        "Simple example" => Dict(1 => ['A', 'E'], 2 => ['D', 'G'], 20 => Char[]),
        "Unicode & mixed case" =>
            Dict(1 => ['a', 'E', 'i'], 2 => ['É', 'Ā'], 4 => ['Ω']),
        "Empty table" => Dict{Int,Vector{Char}}(),
    )[preset]
    scores = transform(legacy_table)
    word_score = sum(ch -> get(scores, lowercase(ch), 0), sample_word; init = 0)
    sorted_pairs = sort!(collect(scores); by = first)
    entries =
        isempty(sorted_pairs) ? "(empty)" :
        join(["'$(k)' => $(v)" for (k, v) ∈ sorted_pairs], ", ")
    md"""
    **Transformed table (`$(typeof(scores))`, $(length(scores)) entries):**

    `$(entries)`

    **Score for `$(repr(sample_word))`:** `$(word_score)`
    """
end

# ╔═╡ 44444444-4444-4444-8444-444444444409
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444410
begin
    @testset "Core ETL" begin
        @test isempty(transform(Dict()))
        @test transform(Dict()) isa Dict{Char,Int}
        @test transform(Dict(1 => ['A'])) == Dict('a' => 1)
        @test transform(Dict(1 => ['A', 'E'], 2 => ['D', 'G'], 20 => [])) ==
              Dict('a' => 1, 'e' => 1, 'd' => 2, 'g' => 2)
    end

    @testset "Edge cases" begin
        @test transform(Dict(Int32(1) => ['A'])) isa Dict{Char,Int32}
        @test transform(Dict{Integer,Vector{Char}}(1 => ['A'])) isa Dict{Char,Int}
        @test transform(Dict(1 => ['a', 'E'], 2 => ['É', 'Ā'])) ==
              Dict('a' => 1, 'e' => 1, 'é' => 2, 'ā' => 2)
        @test transform(Base.ImmutableDict(1 => ('A', 'E'))) == Dict('a' => 1, 'e' => 1)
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
# ╠═44444444-4444-4444-8444-444444444408
# ╟─44444444-4444-4444-8444-444444444409
# ╠═44444444-4444-4444-8444-444444444410
