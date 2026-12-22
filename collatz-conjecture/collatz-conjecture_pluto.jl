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
# Collatz Conjecture

Given a positive integer `n`, repeatedly replace it with `n ÷ 2` (if even) or `3n + 1` (if odd) until reaching `1`. Count the number of steps required.
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`collatz-conjecture.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("collatz-conjecture.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
@bind n_start PlutoUI.Slider(1:200; default = 27, show_value = true)

# ╔═╡ 44444444-4444-4444-8444-444444444407
begin
    steps = collatz_steps(n_start)
    seq = Int[n_start]
    val = n_start
    while val > 1
        val = isodd(val) ? 3val + 1 : val >> 1
        push!(seq, val)
    end
    peak = maximum(seq)
    preview =
        length(seq) ≤ 25 ? join(seq, " → ") :
        join(seq[1:15], " → ") * " → … → " * join(seq[(end-4):end], " → ")
    md"""
    - **Start:** `$(n_start)`
    - **Steps:** `$(steps)`
    - **Peak value:** `$(peak)`
    - **Trajectory:** $(preview)
    """
end

# ╔═╡ 44444444-4444-4444-8444-444444444408
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444409
begin
    @testset "Core examples" begin
        @test collatz_steps(1) === 0
        @test collatz_steps(12) == 9
        @test collatz_steps(16) == 4
        @test collatz_steps(27) == 111
        @test collatz_steps(1_000_000) == 152
    end

    @testset "Edge cases" begin
        @test collatz_steps(12) isa Int
        @test_throws DomainError(0, "n must be > 0") collatz_steps(0)
        @test_throws DomainError(-15, "n must be > 0") collatz_steps(-15)
        @test_throws ArgumentError collatz_steps(true)
        @test_throws ArgumentError collatz_steps(false)
        @test_throws OverflowError collatz_steps(typemax(UInt128))
        @test collatz_steps(BigInt(typemax(UInt128))) == 1661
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
