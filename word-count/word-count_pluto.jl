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
# Word Count

Count the case-insensitive occurrences of each word (ASCII letters, digits, or contractions joined by a single internal apostrophe) in a phrase.
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`word-count.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("word-count.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
@bind phrase PlutoUI.TextField(
    (70, 3);
    default = "\"That's the password: 'PASSWORD 123'!\", cried the Special Agent.\nSo I fled.",
)

# ╔═╡ 44444444-4444-4444-8444-444444444407
begin
    counts = wordcount(phrase)
    if isempty(counts)
        md"**No words found** (`Dict{String,Int}()`)."
    else
        pairs_sorted = sort(collect(counts); by = p -> (-p.second, p.first))
        rows = ["| `$(w)` | $(c) |" for (w, c) ∈ pairs_sorted]
        md"""
        **Found $(sum(values(counts))) word(s) ($(length(counts)) unique):**

        | Word | Count |
        | :--- | ---: |
        $(join(rows, "\n"))
        """
    end
end

# ╔═╡ 44444444-4444-4444-8444-444444444408
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444409
begin
    @testset "Core behavior" begin
        @test wordcount("one fish two fish red fish blue fish") ==
              Dict("one" => 1, "fish" => 4, "two" => 1, "red" => 1, "blue" => 1)
        @test wordcount("Joe can't tell between 'large' and large.") == Dict(
            "joe" => 1,
            "can't" => 1,
            "tell" => 1,
            "between" => 1,
            "large" => 2,
            "and" => 1,
        )
        @test wordcount("hey,my_spacebar_is_broken") ==
              Dict("hey" => 1, "my" => 1, "spacebar" => 1, "is" => 1, "broken" => 1)
    end

    @testset "Edge cases & types" begin
        @test wordcount("") == Dict{String,Int}()
        @test wordcount("") isa Dict{String,Int}
        @test wordcount("''") == Dict{String,Int}()
        @test wordcount("('large') and \"'first: don't laugh'\"") ==
              Dict("large" => 1, "and" => 1, "first" => 1, "don't" => 1, "laugh" => 1)
        @test wordcount("one;two/three") == Dict("one" => 1, "two" => 1, "three" => 1)
        @test wordcount("it''s") == Dict("it" => 1, "s" => 1)
        @test wordcount(SubString("  Hello, World!  ", 3, 15)) ==
              Dict("hello" => 1, "world" => 1)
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
