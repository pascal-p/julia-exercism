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

# ╔═╡ ffffffff-ffff-4fff-8fff-ffffffffff01
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ ffffffff-ffff-4fff-8fff-ffffffffff02
md"""
# Nth Prime

Compute the $n$-th prime number $p_n$ using an incremental, cached odd-only Sieve of Eratosthenes bounded by the Rosser–Schoenfeld inequality $p_n < n(\ln n + \ln\ln n)$ for $n \ge 6$.
"""

# ╔═╡ ffffffff-ffff-4fff-8fff-ffffffffff03
md"""
## Solution (`nth_prime.jl`)
"""

# ╔═╡ ffffffff-ffff-4fff-8fff-ffffffffff04
include("nth_prime.jl")

# ╔═╡ ffffffff-ffff-4fff-8fff-ffffffffff05
md"""
## Interactive Explorer
"""

# ╔═╡ ffffffff-ffff-4fff-8fff-ffffffffff06
@bind n_idx PlutoUI.NumberField(1:1_000_000; default = 10_001)

# ╔═╡ ffffffff-ffff-4fff-8fff-ffffffffff07
begin
    p_n = YaPrime.nth_prime(n_idx)
    bound_note = if n_idx ≥ 6
        lim = ceil(Int, n_idx * (log(n_idx) + log(log(n_idx))))
        "`$(lim)` (headroom: `$(lim - p_n)`)"
    else
        "*(applies for n ≥ 6; served from seed cache)*"
    end
    md"""
    - **Index `n`:** `$(n_idx)`
    - **`n`-th prime `pₙ`:** `$(p_n)`
    - **Rosser–Schoenfeld upper bound:** $(bound_note)
    - **Cached primes in `YaPrime._PRIMES`:** `$(length(YaPrime._PRIMES))`
    """
end

# ╔═╡ ffffffff-ffff-4fff-8fff-ffffffffff08
md"""
## Test Suite
"""

# ╔═╡ ffffffff-ffff-4fff-8fff-ffffffffff09
begin
    @testset "Core & cold-start tests" begin
        @test_throws ArgumentError YaPrime.nth_prime(0)
        @test_throws ArgumentError YaPrime.nth_prime(-1)
        @test_throws ArgumentError YaPrime.nth_prime(true)
        @test_throws ArgumentError YaPrime.nth_prime(false)

        resize!(YaPrime._PRIMES, 6)
        @test YaPrime.nth_prime(10) == 29

        resize!(YaPrime._PRIMES, 6)
        @test YaPrime.nth_prime(100) == 541

        @test YaPrime.nth_prime(1) == 2
        @test YaPrime.nth_prime(6) == 13
        @test YaPrime.nth_prime(10_001) == 104_743
        @test YaPrime.nth_prime(100_001) == 1_299_721
    end
end

# ╔═╡ Cell order:
# ╠═ffffffff-ffff-4fff-8fff-ffffffffff01
# ╟─ffffffff-ffff-4fff-8fff-ffffffffff02
# ╟─ffffffff-ffff-4fff-8fff-ffffffffff03
# ╠═ffffffff-ffff-4fff-8fff-ffffffffff04
# ╟─ffffffff-ffff-4fff-8fff-ffffffffff05
# ╠═ffffffff-ffff-4fff-8fff-ffffffffff06
# ╠═ffffffff-ffff-4fff-8fff-ffffffffff07
# ╟─ffffffff-ffff-4fff-8fff-ffffffffff08
# ╠═ffffffff-ffff-4fff-8fff-ffffffffff09
