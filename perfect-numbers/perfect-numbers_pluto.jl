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

# ╔═╡ 99999999-9999-4999-8999-999999999901
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ 99999999-9999-4999-8999-999999999902
md"""
# Perfect Numbers

Classify a natural number $n$ using Nicomachus' scheme based on its **aliquot sum** $s(n) = \sum_{d \mid n,\, d < n} d$:
- **Perfect:** $s(n) = n$ (e.g. $6, 28, 496, 8128, 33550336$)
- **Abundant:** $s(n) > n$ (e.g. $12, 24, 30$)
- **Deficient:** $s(n) < n$ (e.g. $1, 8$, and all prime numbers)
"""

# ╔═╡ 99999999-9999-4999-8999-999999999903
md"""
## Solution (`perfect-numbers.jl`)
"""

# ╔═╡ 99999999-9999-4999-8999-999999999904
include("perfect-numbers.jl")

# ╔═╡ 99999999-9999-4999-8999-999999999905
md"""
## Interactive Explorer
"""

# ╔═╡ 99999999-9999-4999-8999-999999999906
@bind n_val PlutoUI.NumberField(1:100_000_000; default = 28)

# ╔═╡ 99999999-9999-4999-8999-999999999907
begin
    aliquot = Σ_proper_divisors(n_val)
    category = if isperfect(n_val)
        "Perfect (`aliquot == n`)"
    elseif isabundant(n_val)
        "Abundant (`aliquot > n`)"
    else
        "Deficient (`aliquot < n`)"
    end
    divisors_note = if n_val <= 10_000
        divs = [d for d = 1:(n_val-1) if n_val % d == 0]
        isempty(divs) ? "none (`∅`)" : join(divs, " + ")
    else
        "*(omitted for n > 10,000)*"
    end
    md"""
    - **Number `n`:** `$(n_val)`
    - **Proper divisors:** $(divisors_note)
    - **Aliquot sum `Σ_proper_divisors(n)`:** `$(aliquot)`
    - **Classification:** **$(category)**
    """
end

# ╔═╡ 99999999-9999-4999-8999-999999999908
md"""
## Test Suite
"""

# ╔═╡ 99999999-9999-4999-8999-999999999909
begin
    @testset "Perfect, abundant, and deficient classification" begin
        @test isperfect(6)
        @test isperfect(28)
        @test isperfect(33550336)
        @test isabundant(12)
        @test isabundant(30)
        @test isabundant(Int8(120))
        @test isdeficient(1)
        @test !isperfect(1)
        @test !isabundant(1)
        @test isdeficient(2)
        @test isdeficient(32)
        @test isdeficient(typemax(Int32))
    end

    @testset "Domain validation" begin
        for invalid in (0, -1, false, true)
            @test_throws DomainError isperfect(invalid)
            @test_throws DomainError isabundant(invalid)
            @test_throws DomainError isdeficient(invalid)
        end
    end
end

# ╔═╡ Cell order:
# ╠═99999999-9999-4999-8999-999999999901
# ╟─99999999-9999-4999-8999-999999999902
# ╟─99999999-9999-4999-8999-999999999903
# ╠═99999999-9999-4999-8999-999999999904
# ╟─99999999-9999-4999-8999-999999999905
# ╠═99999999-9999-4999-8999-999999999906
# ╠═99999999-9999-4999-8999-999999999907
# ╟─99999999-9999-4999-8999-999999999908
# ╠═99999999-9999-4999-8999-999999999909
