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
    using Dates
    using PlutoUI
end

# ╔═╡ 44444444-4444-4444-8444-444444444402
md"""
# Gigasecond

Given a moment, determine the moment exactly one gigasecond ($10^9 = 1\,000\,000\,000$ seconds) later.
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`gigasecond.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("gigasecond.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
@bind base_date PlutoUI.DateField(default = Date(2011, 4, 25))

# ╔═╡ 44444444-4444-4444-8444-444444444407
@bind base_time PlutoUI.TimeField(default = Time(0, 0, 0))

# ╔═╡ 44444444-4444-4444-8444-444444444408
begin
    moment = DateTime(base_date, base_time)
    after = add_gigasecond(moment)
    md"""
    - **Start moment:** `$(moment)`
    - **After 1 gigasecond (`+ Second(1_000_000_000)`):** `$(after)`
    - **Elapsed milliseconds:** `$(Dates.value(after - moment))` ms
    """
end

# ╔═╡ 44444444-4444-4444-8444-444444444409
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444410
begin
    @testset "Core samples" begin
        @test add_gigasecond(DateTime("2011-04-25")) == DateTime("2043-01-01T01:46:40")
        @test add_gigasecond(DateTime("1977-06-13")) == DateTime("2009-02-19T01:46:40")
        @test add_gigasecond(DateTime("1959-07-19")) == DateTime("1991-03-27T01:46:40")
        @test add_gigasecond(DateTime("2015-01-24T22:00:00")) ==
              DateTime("2046-10-02T23:46:40")
        @test add_gigasecond(DateTime("2015-01-24T23:59:59")) ==
              DateTime("2046-10-03T01:46:39")
    end

    @testset "Edge cases" begin
        @test add_gigasecond(DateTime(2000, 1, 1, 0, 0, 0, 500)) ==
              DateTime(2031, 9, 9, 1, 46, 40, 500)
        @test add_gigasecond(DateTime(2000, 2, 29)) == DateTime(2031, 11, 7, 1, 46, 40)
        @test add_gigasecond(DateTime(1999, 12, 31, 23, 59, 59)) ==
              DateTime(2031, 9, 9, 1, 46, 39)
        @test add_gigasecond(DateTime(0, 1, 1)) == DateTime(31, 9, 9, 1, 46, 40)
        @test add_gigasecond(DateTime(-100, 6, 15)) == DateTime(-68, 2, 22, 1, 46, 40)
        @test add_gigasecond(Date(2011, 4, 25)) == DateTime("2043-01-01T01:46:40")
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
