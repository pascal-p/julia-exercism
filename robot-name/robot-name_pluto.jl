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

# ╔═╡ 31111111-1111-4111-8111-111111111101
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ 31111111-1111-4111-8111-111111111102
md"""
# Robot Name

Manage robot factory settings: each robot starts unnamed and lazily receives a unique random name (`^[A-Z]{2}[0-9]{3}$`) on first query and after each `reset!`.
"""

# ╔═╡ 31111111-1111-4111-8111-111111111103
md"""
## Solution (`robot-name.jl`)
"""

# ╔═╡ 31111111-1111-4111-8111-111111111104
include("robot-name.jl")

# ╔═╡ 31111111-1111-4111-8111-111111111105
md"""
## Interactive Explorer
"""

# ╔═╡ 31111111-1111-4111-8111-111111111106
@bind batch_size PlutoUI.Slider(1:20; default = 5, show_value = true)

# ╔═╡ 31111111-1111-4111-8111-111111111107
@bind regenerate PlutoUI.CounterButton("Generate & Reset Batch")

# ╔═╡ 31111111-1111-4111-8111-111111111108
begin
    regenerate
    rows = String[]
    for ix ∈ 1:batch_size
        r = Robot()
        initial = name(r)
        reset!(r)
        after_reset = name(r)
        push!(rows, "| $(ix) | `$(initial)` | `$(after_reset)` |")
    end
    md"""
    **Generated $(batch_size) robot(s)** (`$(NAME_POOL.remaining)` / `$(MAX_NAMES)` names remaining in pool):

    | # | Initial Name | After `reset!` |
    | ---: | :---: | :---: |
    $(join(rows, "\n"))
    """
end

# ╔═╡ 31111111-1111-4111-8111-111111111109
md"""
## Test Suite
"""

# ╔═╡ 31111111-1111-4111-8111-111111111110
begin
    is_valid_name(s) = occursin(r"^[A-Z]{2}[0-9]{3}$", s)

    @testset "Core Robot behavior" begin
        r1 = Robot()
        n1 = name(r1)
        @test is_valid_name(n1)
        @test name(r1) == n1

        @test reset!(r1) === r1
        n2 = name(r1)
        @test is_valid_name(n2)
        @test n2 ≠ n1

        r2 = Robot()
        @test is_valid_name(name(r2))
        @test name(r2) ≠ n2
    end

    @testset "Pool exhaustion & boundary names" begin
        @test _format_name(0) == "AA000"
        @test _format_name(MAX_NAMES - 1) == "ZZ999"

        pool = NamePool(200)
        seen = Set(_next_name!(pool) for _ ∈ 1:200)
        @test length(seen) == 200
        @test all(is_valid_name, seen)
        @test_throws ErrorException _next_name!(pool)
    end
end

# ╔═╡ Cell order:
# ╠═31111111-1111-4111-8111-111111111101
# ╟─31111111-1111-4111-8111-111111111102
# ╟─31111111-1111-4111-8111-111111111103
# ╠═31111111-1111-4111-8111-111111111104
# ╟─31111111-1111-4111-8111-111111111105
# ╠═31111111-1111-4111-8111-111111111106
# ╠═31111111-1111-4111-8111-111111111107
# ╠═31111111-1111-4111-8111-111111111108
# ╟─31111111-1111-4111-8111-111111111109
# ╠═31111111-1111-4111-8111-111111111110
