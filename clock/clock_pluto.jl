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

# ╔═╡ c10c0001-0001-4000-8000-000000000001
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Dates
    using Test
    using PlutoUI
end

# ╔═╡ c10c0001-0001-4000-8000-000000000002
md"""
# Clock

A 24-hour clock without dates supporting modular normalization of hours, minutes, and seconds, period arithmetic (`+` / `-`), equality comparison, and `"HH:MM"` / `"HH:MM:SS"` formatting.
"""

# ╔═╡ c10c0001-0001-4000-8000-000000000003
md"""
## Solution (`clock.jl`)
"""

# ╔═╡ c10c0001-0001-4000-8000-000000000004
include("clock.jl")

# ╔═╡ c10c0001-0001-4000-8000-000000000005
md"""
## Interactive Explorer
"""

# ╔═╡ c10c0001-0001-4000-8000-000000000006
md"""
Hour: $(@bind h PlutoUI.NumberField(-200:200; default = 10))
Minute: $(@bind m PlutoUI.NumberField(-5000:5000; default = 30))
Second: $(@bind s PlutoUI.NumberField(-10000:10000; default = 0))
"""

# ╔═╡ c10c0001-0001-4000-8000-000000000007
md"""
Delta minutes (`±`): $(@bind dm PlutoUI.NumberField(-5000:5000; default = 45))
Delta seconds (`±`): $(@bind ds PlutoUI.NumberField(-10000:10000; default = 0))
"""

# ╔═╡ c10c0001-0001-4000-8000-000000000008
begin
    c = Clock(h, m, s)
    c_plus = c + Dates.Minute(dm) + Dates.Second(ds)
    c_minus = c - Dates.Minute(dm) - Dates.Second(ds)
    md"""
    - **Clock(`$(h)`, `$(m)`, `$(s)`):** `$(sprint(show, c))`
    - **`+ Minute($(dm)) + Second($(ds))`:** `$(sprint(show, c_plus))`
    - **`- Minute($(dm)) - Second($(ds))`:** `$(sprint(show, c_minus))`
    """
end

# ╔═╡ c10c0001-0001-4000-8000-000000000009
md"""
## Test Suite
"""

# ╔═╡ c10c0001-0001-4000-8000-000000000010
begin
    @testset "Clock construction & equality" begin
        @test Clock(8, 0) == Clock(8, 0)
        @test Clock(24, 0) == Clock(0, 0)
        @test Clock(25, 160) == Clock(3, 40)
        @test Clock(-121, -5810) == Clock(22, 10)
        @test Clock(1, 1, -180) == Clock(0, 58, 0)
    end

    @testset "Arithmetic & display" begin
        @test Clock(23, 59) + Dates.Minute(2) == Clock(0, 1)
        @test Dates.Minute(2) + Clock(23, 59) == Clock(0, 1)
        @test Clock(0, 3) - Dates.Minute(4) == Clock(23, 59)
        @test Clock(10, 0, 30) + Dates.Minute(3) == Clock(10, 3, 30)
        @test Clock(2, 0, 0) - Dates.Second(3700) == Clock(0, 58, 20)
        @test Clock(10, 0, 0) + (Dates.Hour(1) + Dates.Minute(30) + Dates.Second(15)) ==
              Clock(11, 30, 15)
        @test sprint(show, Clock(8, 0)) == "\"08:00\""
        @test sprint(show, Clock(8, 0, 5)) == "\"08:00:05\""
    end

    @testset "Overflow safety" begin
        @test Clock(typemax(Int), 60) == Clock(8, 0)
        @test Clock(typemin(Int), -60) == Clock(15, 0)
        @test Clock(0, 0) - Dates.Minute(10^18 + 1) == Clock(13, 19)
    end
end

# ╔═╡ Cell order:
# ╠═c10c0001-0001-4000-8000-000000000001
# ╟─c10c0001-0001-4000-8000-000000000002
# ╟─c10c0001-0001-4000-8000-000000000003
# ╠═c10c0001-0001-4000-8000-000000000004
# ╟─c10c0001-0001-4000-8000-000000000005
# ╠═c10c0001-0001-4000-8000-000000000006
# ╠═c10c0001-0001-4000-8000-000000000007
# ╠═c10c0001-0001-4000-8000-000000000008
# ╟─c10c0001-0001-4000-8000-000000000009
# ╠═c10c0001-0001-4000-8000-000000000010
