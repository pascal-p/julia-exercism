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

# ╔═╡ 77777777-7777-4777-8777-777777777701
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ 77777777-7777-4777-8777-777777777702
md"""
# Affine Cipher

Create an implementation of the affine cipher over the 26-letter ASCII Latin alphabet:
- Encryption: $E(x) = (\alpha x + \beta) \bmod 26$ (output grouped in 5-character blocks)
- Decryption: $D(y) = \alpha^{-1}(y - \beta) \bmod 26$ (where $\gcd(\alpha, 26) = 1$)
"""

# ╔═╡ 77777777-7777-4777-8777-777777777703
md"""
## Solution (`affine-cipher.jl`)
"""

# ╔═╡ 77777777-7777-4777-8777-777777777704
include("affine-cipher.jl")

# ╔═╡ 77777777-7777-4777-8777-777777777705
md"""
## Interactive Explorer
"""

# ╔═╡ 77777777-7777-4777-8777-777777777706
@bind α_key PlutoUI.Select([1, 3, 5, 7, 9, 11, 15, 17, 19, 21, 23, 25]; default = 5)

# ╔═╡ 77777777-7777-4777-8777-777777777707
@bind β_key PlutoUI.Slider(-26:26; default = 7, show_value = true)

# ╔═╡ 77777777-7777-4777-8777-777777777708
@bind plaintext PlutoUI.TextField(
    (48, 1);
    default = "The quick brown fox jumps over the lazy dog.",
)

# ╔═╡ 77777777-7777-4777-8777-777777777709
begin
    a_inv = mod(xgcd(mod(α_key, M), M)[2], M)
    encoded = encode(plaintext, α_key, β_key)
    decoded = decode(encoded, α_key, β_key)
    md"""
    - **Key:** `α = $(α_key)` (`α⁻¹ mod 26 = $(a_inv)`), `β = $(β_key)`
    - **Plaintext:** `$(plaintext)`
    - **Encoded (`encode`):** `$(encoded)`
    - **Decoded (`decode`):** `$(decoded)`
    """
end

# ╔═╡ 77777777-7777-4777-8777-777777777710
md"""
## Test Suite
"""

# ╔═╡ 77777777-7777-4777-8777-777777777711
begin
    @testset "Encoding" begin
        @test encode("yes", 5, 7) == "xbt"
        @test encode("OMG", 21, 3) == "lvz"
        @test encode("Testing,1 2 3, testing.", 3, 4) == "jqgjc rw123 jqgjc rw"
        @test encode("The quick brown fox jumps over the lazy dog.", 17, 33) ==
              "swxtj npvyk lruol iejdc blaxk swxmh qzglf"
        @test encode("yes", 5, 7) isa String
        @test_throws ArgumentError encode("This is a test.", 6, 17)
        @test_throws ArgumentError encode("yes", 0, 7)
    end

    @testset "Decoding & edge cases" begin
        @test decode("tytgn fjr", 3, 7) == "exercism"
        @test decode("odpoz ub123 odpoz ub", 25, 7) == "testing123testing"
        @test decode(encode("a", 5, -7), 5, -7) == "a"
        @test decode(encode("yes", -5, 7), -5, 7) == "yes"
        @test decode(encode("yes", typemax(Int), 1), typemax(Int), 1) == "yes"
        @test_throws ArgumentError decode("Test", 13, 5)
    end
end

# ╔═╡ Cell order:
# ╠═77777777-7777-4777-8777-777777777701
# ╟─77777777-7777-4777-8777-777777777702
# ╟─77777777-7777-4777-8777-777777777703
# ╠═77777777-7777-4777-8777-777777777704
# ╟─77777777-7777-4777-8777-777777777705
# ╠═77777777-7777-4777-8777-777777777706
# ╠═77777777-7777-4777-8777-777777777707
# ╠═77777777-7777-4777-8777-777777777708
# ╠═77777777-7777-4777-8777-777777777709
# ╟─77777777-7777-4777-8777-777777777710
# ╠═77777777-7777-4777-8777-777777777711
