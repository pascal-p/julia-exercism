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

# ╔═╡ aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa01
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa02
md"""
# High Scores

Manage a Frogger high-score list: retrieve the `latest` score, the `personal_best`, and the `personal_top_3` highest scores in $O(n)$ time via `partialsort`.
"""

# ╔═╡ aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa03
md"""
## Solution (`high_scores.jl`)
"""

# ╔═╡ aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa04
include("high_scores.jl")

# ╔═╡ aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa05
md"""
## Interactive Explorer
"""

# ╔═╡ aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa06
@bind scores_text PlutoUI.TextField(
    (52, 1);
    default = "10, 30, 90, 30, 100, 20, 10, 0, 30, 40, 40, 70, 70",
)

# ╔═╡ aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa07
begin
    parsed = try
        tokens = split(scores_text, r"[,\s]+"; keepempty = false)
        parse.(Int, tokens)
    catch e
        e
    end

    if parsed isa Exception
        md"**Parse error:** `$(parsed)`"
    else
        try
            md"""
            - **Scores:** `$(parsed)`
            - **Latest (`latest`):** `$(latest(parsed))`
            - **Personal best (`personal_best`):** `$(personal_best(parsed))`
            - **Personal top 3 (`personal_top_3`):** `$(personal_top_3(parsed))`
            """
        catch e
            md"**Validation error:** `$(e)`"
        end
    end
end

# ╔═╡ aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa08
md"""
## Test Suite
"""

# ╔═╡ aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa09
begin
    @testset "Core high-score operations" begin
        @test latest([100, 0, 90, 30]) == 30
        @test personal_best([40, 90, 70, 60, 50]) == 90
        @test personal_top_3([10, 30, 90, 30, 100, 20, 10, 0, 30, 40, 40, 70, 70]) ==
              [100, 90, 70]
        @test personal_top_3([30, 70]) == [70, 30]
        @test personal_top_3([40]) == [40]
    end

    @testset "Large integers, non-mutation, and validation" begin
        @test latest(BigInt[10, 20, 30]) == 30
        @test personal_best([Int128(10)^30, Int128(1)]) == Int128(10)^30
        @test personal_top_3(BigInt[10, 30, 20, 40]) == [40, 30, 20]
        @test_throws ArgumentError latest(Int[])
        @test_throws ArgumentError personal_best([-10, 20])
        @test_throws ArgumentError personal_top_3(UInt[])
    end
end

# ╔═╡ Cell order:
# ╠═aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa01
# ╟─aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa02
# ╟─aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa03
# ╠═aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa04
# ╟─aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa05
# ╠═aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa06
# ╠═aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa07
# ╟─aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa08
# ╠═aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa09
