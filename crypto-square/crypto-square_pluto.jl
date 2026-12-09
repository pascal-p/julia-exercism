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
# Crypto Square

Classic square-code cipher: normalize English text to lowercase ASCII alphanumerics, arrange into an $r \times c$ rectangle ($c \ge r$, $c - r \le 1$), and read down the columns in `c` chunks of length `r` separated by spaces.
"""

# ╔═╡ 99999999-9999-4999-8999-999999999903
md"""
## Solution (`crypto_square.jl`)
"""

# ╔═╡ 99999999-9999-4999-8999-999999999904
include("crypto_square.jl")

# ╔═╡ 99999999-9999-4999-8999-999999999905
md"""
## Interactive Explorer
"""

# ╔═╡ 99999999-9999-4999-8999-999999999906
@bind plaintext PlutoUI.TextField(
    (54, 1);
    default = "If man was meant to stay on the ground, god would have given us roots.",
)

# ╔═╡ 99999999-9999-4999-8999-999999999907
begin
    norm_txt = normalize_src(plaintext)
    n = ncodeunits(norm_txt)
    r, c = square_coeff(n)
    encoded = cipher_text(plaintext)
    rect_rows =
        n == 0 ? "" : join([rpad(norm_txt[ix:min(ix+c-1, n)], c) for ix = 1:c:n], "\n")
    md"""
    - **Plaintext:** `$(plaintext)`
    - **Normalized (`n = $(n)`):** `$(norm_txt)`
    - **Rectangle (`r × c`):** `$(r) × $(c)`
    - **Ciphertext:** `$(encoded)`

    ```text
    $(rect_rows)
    ```
    """
end

# ╔═╡ 99999999-9999-4999-8999-999999999908
md"""
## Test Suite
"""

# ╔═╡ 99999999-9999-4999-8999-999999999909
begin
    @testset "cipher_text & square_coeff" begin
        @test cipher_text("") == ""
        @test cipher_text("   ") == ""
        @test cipher_text("...!@#") == ""
        @test cipher_text("This is fun!") == "tsf hiu isn"
        @test cipher_text("Chill out.") == "clu hlt io "
        @test cipher_text(
            "If man was meant to stay on the ground, god would have given us roots.",
        ) == "imtgdvs fearwer mayoogo anouuio ntnnlvt wttddes aohghn  sseoau "
        @test cipher_text("This is fun!") isa String
        @test square_coeff(2) == (1, 2)
        @test square_coeff(6) == (2, 3)
        @test square_coeff(12) == (3, 4)
        @test square_coeff(56) == (7, 8)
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
