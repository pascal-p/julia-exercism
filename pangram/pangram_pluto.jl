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
# Pangram

Determine whether a sentence contains every ASCII letter (`'a'`–`'z'`, case insensitive) at least once.
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`pangram.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("pangram.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
@bind sentence PlutoUI.TextField(
    (60, 1);
    default = "The quick brown fox jumps over the lazy dog.",
)

# ╔═╡ 44444444-4444-4444-8444-444444444407
begin
    is_pan = ispangram(sentence)
    seen = Set(isascii(ch) && isletter(ch) ? lowercase(ch) : nothing for ch ∈ sentence)
    missing_letters = [ch for ch ∈ 'a':'z' if ch ∉ seen]
    status = is_pan ? "✅ **Pangram!**" : "❌ **Not a pangram**"
    details = if isempty(missing_letters)
        "All 26 ASCII letters are present."
    else
        "Missing ($(length(missing_letters))): `$(join(missing_letters, " "))`"
    end
    md"""
    $status

    $details
    """
end

# ╔═╡ 44444444-4444-4444-8444-444444444408
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444409
begin
    @testset "Core cases" begin
        @test !ispangram("")
        @test ispangram("the quick brown fox jumps over the lazy dog")
        @test ispangram("abcdefghijklmnopqrstuvwxyz")
        @test !ispangram("a quick movement of the enemy will jeopardize five gunboats")
        @test ispangram("\"Five quacking Zephyrs jolt my wax bed.\"")
    end

    @testset "Edge cases" begin
        @test !ispangram("bcdefghijklmnopqrstuvwxyz")
        @test !ispangram("abcdefghijklmnopqrstuvwxy")
        @test !ispangram("abcdefghİjklmnopqrstuvwxyz")
        @test !ispangram("abcdéfghijklmnopqrstuvwxyz")
        @test !ispangram("abcdefghijklmnopqrßtuvwxyz")
        @test ispangram(SubString("xxxabcdefghijklmnopqrstuvwxyzxxx", 4:29))
        @test ispangram("abcdefghijklmnopqrstuvwxyz") isa Bool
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
