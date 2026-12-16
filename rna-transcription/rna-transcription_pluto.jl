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

# ╔═╡ eeeeeeee-eeee-4eee-8eee-eeeeeeeeee01
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ eeeeeeee-eeee-4eee-8eee-eeeeeeeeee02
md"""
# RNA Transcription

Transcribe a DNA strand into its RNA complement (`G → C`, `C → G`, `T → A`, `A → U`), accepting uppercase or lowercase nucleotides and throwing `ErrorException` on invalid characters.
"""

# ╔═╡ eeeeeeee-eeee-4eee-8eee-eeeeeeeeee03
md"""
## Solution (`rna-transcription.jl`)
"""

# ╔═╡ eeeeeeee-eeee-4eee-8eee-eeeeeeeeee04
include("rna-transcription.jl")

# ╔═╡ eeeeeeee-eeee-4eee-8eee-eeeeeeeeee05
md"""
## Interactive Explorer
"""

# ╔═╡ eeeeeeee-eeee-4eee-8eee-eeeeeeeeee06
@bind dna_strand PlutoUI.TextField((48, 1); default = "ACGTGGTCTTAA")

# ╔═╡ eeeeeeee-eeee-4eee-8eee-eeeeeeeeee07
begin
    try
        rna = to_rna(dna_strand)
        links = repeat('|', length(rna))
        md"""
        - **DNA input:** `$(dna_strand)`
        - **RNA complement (`to_rna`):** `$(rna)`

        ```text
        DNA: $(uppercase(dna_strand))
             $(links)
        RNA: $(rna)
        ```
        """
    catch e
        md"**Error:** `$(e)`"
    end
end

# ╔═╡ eeeeeeee-eeee-4eee-8eee-eeeeeeeeee08
md"""
## Test Suite
"""

# ╔═╡ eeeeeeee-eeee-4eee-8eee-eeeeeeeeee09
begin
    @testset "Core transcription" begin
        @test to_rna("") == ""
        @test to_rna("C") == "G"
        @test to_rna("g") == "C"
        @test to_rna("T") == "A"
        @test to_rna("a") == "U"
        @test to_rna("ACGTGGTCTTAA") == "UGCACCAGAAUU"
        @test to_rna(SubString("acgtggtcttaa", 1, 12)) == "UGCACCAGAAUU"
    end

    @testset "Invalid nucleotides" begin
        @test_throws ErrorException to_rna("U")
        @test_throws ErrorException to_rna("XXX")
        @test_throws ErrorException to_rna("ACGTXXXCTTAA")
        @test_throws ErrorException to_rna("ACGTé")
    end
end

# ╔═╡ Cell order:
# ╠═eeeeeeee-eeee-4eee-8eee-eeeeeeeeee01
# ╟─eeeeeeee-eeee-4eee-8eee-eeeeeeeeee02
# ╟─eeeeeeee-eeee-4eee-8eee-eeeeeeeeee03
# ╠═eeeeeeee-eeee-4eee-8eee-eeeeeeeeee04
# ╟─eeeeeeee-eeee-4eee-8eee-eeeeeeeeee05
# ╠═eeeeeeee-eeee-4eee-8eee-eeeeeeeeee06
# ╠═eeeeeeee-eeee-4eee-8eee-eeeeeeeeee07
# ╟─eeeeeeee-eeee-4eee-8eee-eeeeeeeeee08
# ╠═eeeeeeee-eeee-4eee-8eee-eeeeeeeeee09
