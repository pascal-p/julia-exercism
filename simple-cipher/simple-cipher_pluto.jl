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

# ╔═╡ 88888888-8888-4888-8888-888888888801
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ 88888888-8888-4888-8888-888888888802
md"""
# Simple Cipher

Repeating-key substitution cipher over the 36-character lowercase alphanumeric alphabet (`a`–`z`, `0`–`9`), with `@key_checker` macro validation (length ≥ 4, lowercase `[a-z0-9]`, or auto-generated 100-char random key when omitted).
"""

# ╔═╡ 88888888-8888-4888-8888-888888888803
md"""
## Solution (`simple_cipher.jl`)
"""

# ╔═╡ 88888888-8888-4888-8888-888888888804
include("simple_cipher.jl")

# ╔═╡ 88888888-8888-4888-8888-888888888805
md"""
## Interactive Explorer
"""

# ╔═╡ 88888888-8888-4888-8888-888888888806
@bind key_input PlutoUI.TextField((32, 1); default = "dabc")

# ╔═╡ 88888888-8888-4888-8888-888888888807
@bind plaintext PlutoUI.TextField((48, 1); default = "Free Will is nothing but an Illusion")

# ╔═╡ 88888888-8888-4888-8888-888888888808
begin
    try
        encoded = encode(plaintext, key_input)
        decoded = decode(encoded, key_input)
        md"""
        - **Key:** `$(key_input)`
        - **Plaintext:** `$(plaintext)`
        - **Encoded (`encode`):** `$(encoded)`
        - **Decoded (`decode`):** `$(decoded)`
        """
    catch e
        md"""
        **Error:** `$(e)`
        """
    end
end

# ╔═╡ 88888888-8888-4888-8888-888888888809
md"""
## Test Suite
"""

# ╔═╡ 88888888-8888-4888-8888-888888888810
begin
    @testset "encode & decode" begin
        @test encode("aaaa", "abcd") == "abcd"
        @test decode("abcd", "abcd") == "aaaa"
        @test encode("aaaaaaaa", "abcd") == "abcdabcd"
        @test encode("Iamapandabear", "qayaeaagaciai") == "yaaatanjadmaz"
        @test decode("irfgzimnlsoqwhjpjbvvdnjnoutkrn", "dabc") ==
              "freewillisnothingbutanillusion"
        @test encode(SubString("hello world", 1, 5), "aaaa") == "hello"
        @test length(encode("hello")) == 5
        @test_throws ArgumentError encode("hello", "abc")
        @test_throws ArgumentError decode("This is a test.", "-----")
    end
end

# ╔═╡ Cell order:
# ╠═88888888-8888-4888-8888-888888888801
# ╟─88888888-8888-4888-8888-888888888802
# ╟─88888888-8888-4888-8888-888888888803
# ╠═88888888-8888-4888-8888-888888888804
# ╟─88888888-8888-4888-8888-888888888805
# ╠═88888888-8888-4888-8888-888888888806
# ╠═88888888-8888-4888-8888-888888888807
# ╠═88888888-8888-4888-8888-888888888808
# ╟─88888888-8888-4888-8888-888888888809
# ╠═88888888-8888-4888-8888-888888888810
