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

# ╔═╡ dddddddd-dddd-4ddd-8ddd-dddddddddd01
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ dddddddd-dddd-4ddd-8ddd-dddddddddd02
md"""
# Acronym

Convert a phrase into its uppercase acronym, handling hyphens, punctuation, internal apostrophes (`Halley's`), underscore emphasis (`_Not_`), and full Unicode letters (`École`).
"""

# ╔═╡ dddddddd-dddd-4ddd-8ddd-dddddddddd03
md"""
## Solution (`acronym.jl`)
"""

# ╔═╡ dddddddd-dddd-4ddd-8ddd-dddddddddd04
include("acronym.jl")

# ╔═╡ dddddddd-dddd-4ddd-8ddd-dddddddddd05
md"""
## Interactive Explorer
"""

# ╔═╡ dddddddd-dddd-4ddd-8ddd-dddddddddd06
@bind style_choice PlutoUI.Select(
    [
        Lazy() => "Lazy() — generator over eachmatch |> join",
        Eager() => "Eager() — broadcasted .|> over eachmatch |> join",
    ];
    default = Lazy(),
)

# ╔═╡ dddddddd-dddd-4ddd-8ddd-dddddddddd07
@bind phrase PlutoUI.TextField((52, 1); default = "Complementary metal-oxide semiconductor")

# ╔═╡ dddddddd-dddd-4ddd-8ddd-dddddddddd08
begin
    words = [m.match for m ∈ eachmatch(WORD_RE, phrase)]
    result = acronym(phrase; style = style_choice)
    md"""
    - **Strategy:** `$(typeof(style_choice))`
    - **Matched words (`WORD_RE`):** `$(words)`
    - **Acronym:** `$(result)`
    """
end

# ╔═╡ dddddddd-dddd-4ddd-8ddd-dddddddddd09
md"""
## Test Suite
"""

# ╔═╡ dddddddd-dddd-4ddd-8ddd-dddddddddd10
begin
    @testset "Style: $(typeof(style))" for style ∈ (Lazy(), Eager())
        @test acronym("", style) == ""
        @test acronym("Portable Network Graphics"; style) == "PNG"
        @test acronym("Complementary metal-oxide semiconductor", style) == "CMOS"
        @test acronym("Halley's Comet", style) == "HC"
        @test acronym("The Road _Not_ Taken", style) == "TRNT"
        @test acronym("Hello ! World", style) == "HW"
        @test acronym("((Hello)) World", style) == "HW"
        @test acronym(" ! - ? ", style) == ""
        @test acronym("École Polytechnique", style) == "ÉP"
        @test acronym(SubString("Portable Network Graphics", 1, 25), style) == "PNG"
    end
end

# ╔═╡ Cell order:
# ╠═dddddddd-dddd-4ddd-8ddd-dddddddddd01
# ╟─dddddddd-dddd-4ddd-8ddd-dddddddddd02
# ╟─dddddddd-dddd-4ddd-8ddd-dddddddddd03
# ╠═dddddddd-dddd-4ddd-8ddd-dddddddddd04
# ╟─dddddddd-dddd-4ddd-8ddd-dddddddddd05
# ╠═dddddddd-dddd-4ddd-8ddd-dddddddddd06
# ╠═dddddddd-dddd-4ddd-8ddd-dddddddddd07
# ╠═dddddddd-dddd-4ddd-8ddd-dddddddddd08
# ╟─dddddddd-dddd-4ddd-8ddd-dddddddddd09
# ╠═dddddddd-dddd-4ddd-8ddd-dddddddddd10
