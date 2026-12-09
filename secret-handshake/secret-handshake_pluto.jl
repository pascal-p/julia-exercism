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
# Secret Handshake

Decode the lowest 5 bits of a non-negative integer into a sequence of secret handshake actions:
- `0b00001` (`1`): `"wink"`
- `0b00010` (`2`): `"double blink"`
- `0b00100` (`4`): `"close your eyes"`
- `0b01000` (`8`): `"jump"`
- `0b10000` (`16`): reverse the order of actions
"""

# ╔═╡ aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa03
md"""
## Solution (`secret-handshake.jl`)
"""

# ╔═╡ aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa04
include("secret-handshake.jl")

# ╔═╡ aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa05
md"""
## Interactive Explorer
"""

# ╔═╡ aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa06
@bind code PlutoUI.Slider(0:63; default = 19, show_value = true)

# ╔═╡ aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa07
begin
    actions = secret_handshake(code)
    reversed = !iszero(code & 16)
    md"""
    - **Code:** `$(code)` (`0b$(string(code; base = 2, pad = 6))`)
    - **Reverse bit (`16`):** `$(reversed)`
    - **Actions:** `$(isempty(actions) ? "(none)" : join(actions, " → "))`
    """
end

# ╔═╡ aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa08
md"""
## Test Suite
"""

# ╔═╡ aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaa09
begin
    @testset "secret_handshake" begin
        @test secret_handshake(0) == String[]
        @test secret_handshake(0) isa Vector{String}
        @test secret_handshake(1) == ["wink"]
        @test secret_handshake(3) == ["wink", "double blink"]
        @test secret_handshake(19) == ["double blink", "wink"]
        @test secret_handshake(15) == ["wink", "double blink", "close your eyes", "jump"]
        @test secret_handshake(31) == ["jump", "close your eyes", "double blink", "wink"]
        @test secret_handshake(32) == String[]
        @test secret_handshake(typemax(Int)) ==
              ["jump", "close your eyes", "double blink", "wink"]
        @test secret_handshake(BigInt(2)^100 + 19) == ["double blink", "wink"]
        @test_throws ArgumentError secret_handshake(-1)
        @test_throws ArgumentError secret_handshake(true)
        @test_throws ArgumentError secret_handshake(:foo)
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
