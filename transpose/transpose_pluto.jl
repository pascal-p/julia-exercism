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
# Transpose

Given an input text, output it transposed. Rows shorter than a later row are left-padded with spaces; no trailing padding is added on the right, and spaces present in the input are preserved.
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`transpose.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("transpose.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
@bind raw_text PlutoUI.TextField(
    (40, 5);
    default = "The first line.\nThe second line.\nAnd a third!",
)

# ╔═╡ 44444444-4444-4444-8444-444444444407
begin
    input_lines = split(raw_text, '\n')
    output_lines = transpose_strings(input_lines)
    md"""
    **Input ($(length(input_lines)) line(s)):**

    ```text
    $(join(input_lines, "\n"))
    ```

    **Transposed ($(length(output_lines)) line(s)):**

    ```text
    $(join(output_lines, "\n"))
    ```
    """
end

# ╔═╡ 44444444-4444-4444-8444-444444444408
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444409
begin
    @testset "Core cases" begin
        @test transpose_strings(["ABC", "DEF"]) == ["AD", "BE", "CF"]
        @test transpose_strings(["ABC", "DE"]) == ["AD", "BE", "C"]
        @test transpose_strings(["AB", "DEF"]) == ["AD", "BE", " F"]
        @test transpose_strings(["a ", "b"]) == ["ab", " "]
    end

    @testset "Edge cases" begin
        @test transpose_strings(String[]) == String[]
        @test transpose_strings(String[]) isa Vector{String}
        @test transpose_strings([""]) == String[]
        @test transpose_strings(["a", "b\0c"]) == ["ab", " \0", " c"]
        @test transpose_strings(["αβ", "12"]) == ["α1", "β2"]
        @test transpose_strings(["あ", "ab"]) == ["あa", " b"]
        @test transpose_strings(split("ABC\nDE", '\n')) == ["AD", "BE", "C"]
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
