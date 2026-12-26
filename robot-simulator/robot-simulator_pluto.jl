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

# ╔═╡ 51111111-1111-4111-8111-111111111101
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ 51111111-1111-4111-8111-111111111102
md"""
# Robot Simulator

Simulate a robot on an infinite 2D integer grid supporting three movements: turn right (`R`), turn left (`L`), and advance (`A`), with coordinates increasing to the north and east.
"""

# ╔═╡ 51111111-1111-4111-8111-111111111103
md"""
## Solution (`robot-simulator.jl`)
"""

# ╔═╡ 51111111-1111-4111-8111-111111111104
include("robot-simulator.jl")

# ╔═╡ 51111111-1111-4111-8111-111111111105
md"""
## Interactive Explorer
"""

# ╔═╡ 51111111-1111-4111-8111-111111111106
@bind start_x PlutoUI.NumberField(-20:20; default = 7)

# ╔═╡ 51111111-1111-4111-8111-111111111107
@bind start_y PlutoUI.NumberField(-20:20; default = 3)

# ╔═╡ 51111111-1111-4111-8111-111111111108
@bind start_dir PlutoUI.Select([NORTH, EAST, SOUTH, WEST]; default = NORTH)

# ╔═╡ 51111111-1111-4111-8111-111111111109
@bind instrs PlutoUI.TextField((30, 1); default = "RAALAL")

# ╔═╡ 51111111-1111-4111-8111-111111111110
begin
    try
        r = Robot((start_x, start_y), start_dir)
        move!(r, instrs)
        trace_robot = Robot((start_x, start_y), start_dir)
        steps = [
            "| 0 | `start` | `($(position(trace_robot).x), $(position(trace_robot).y))` | `$(heading(trace_robot))` |",
        ]
        for (ix, ch) ∈ enumerate(instrs)
            move!(trace_robot, string(ch))
            p = position(trace_robot)
            push!(
                steps,
                "| $(ix) | `$(uppercase(ch))` | `($(p.x), $(p.y))` | `$(heading(trace_robot))` |",
            )
        end
        md"""
        - **Start:** `($(start_x), $(start_y))` facing `$(start_dir)`
        - **Instructions:** `"$(instrs)"`
        - **Final state:** `($(position(r).x), $(position(r).y))` facing `$(heading(r))`

        | Step | Instruction | Position | Heading |
        | ---: | :---: | :---: | :--- |
        $(join(steps, "\n"))
        """
    catch e
        md"**Error:** `$(e)`"
    end
end

# ╔═╡ 51111111-1111-4111-8111-111111111111
md"""
## Test Suite
"""

# ╔═╡ 51111111-1111-4111-8111-111111111112
begin
    @testset "Core robot movements" begin
        r = Robot((7, 3), NORTH)
        @test move!(r, "RAALAL") === r
        @test position(r) == Point(9, 4)
        @test heading(r) == WEST

        r2 = Robot((0, 0), NORTH)
        move!(r2, "LAAARALA")
        @test position(r2) == Point(-4, 1)
        @test heading(r2) == WEST

        r3 = Robot((2, -7), EAST)
        move!(r3, "RRAAAAALA")
        @test position(r3) == Point(-3, -8)
        @test heading(r3) == SOUTH

        r4 = Robot((8, 4), SOUTH)
        move!(r4, "LAAARRRALLLL")
        @test position(r4) == Point(11, 5)
        @test heading(r4) == NORTH
    end

    @testset "Edge cases & contracts" begin
        r = Robot((8, 4), SOUTH)
        @test_throws ArgumentError move!(r, "LAMB")
        @test position(r) == Point(8, 4)
        @test heading(r) == SOUTH

        p0 = position(r)
        advance!(r)
        @test p0 == Point(8, 4)
        @test position(r) == Point(8, 3)

        @test Point(Int32(1), Int32(2)) == Point(1, 2)
        @test hash(Point(Int32(1), Int32(2))) == hash(Point(1, 2))
        @test iszero(Point(0, 0))
    end
end

# ╔═╡ Cell order:
# ╠═51111111-1111-4111-8111-111111111101
# ╟─51111111-1111-4111-8111-111111111102
# ╟─51111111-1111-4111-8111-111111111103
# ╠═51111111-1111-4111-8111-111111111104
# ╟─51111111-1111-4111-8111-111111111105
# ╠═51111111-1111-4111-8111-111111111106
# ╠═51111111-1111-4111-8111-111111111107
# ╠═51111111-1111-4111-8111-111111111108
# ╠═51111111-1111-4111-8111-111111111109
# ╠═51111111-1111-4111-8111-111111111110
# ╟─51111111-1111-4111-8111-111111111111
# ╠═51111111-1111-4111-8111-111111111112
