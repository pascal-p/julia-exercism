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
# Nucleotide Count

Count how many times each DNA nucleotide (`'A'`, `'C'`, `'G'`, `'T'`) occurs in a single-stranded DNA sequence. Input is matched case-insensitively and normalized to uppercase; any invalid character throws a `DomainError`.
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`nucleotide-count.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("nucleotide-count.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
@bind strand PlutoUI.TextField(
    (75, 1);
    default = "AGCTTTTCATTCTGACTGCAACGGGCAATATGTCTCTGTGTGGATTAAAAAAAGAGTGTCTGATAGCAGC",
)

# ╔═╡ 44444444-4444-4444-8444-444444444407
try
    counts = count_nucleotides(strand)
    total = length(strand)
    names = Dict('A' => "Adenine", 'C' => "Cytosine", 'G' => "Guanine", 'T' => "Thymine")
    rows = [
        begin
            c = counts[n]
            pct = total == 0 ? 0.0 : round(100c / total; digits = 1)
            "| `'$n'` ($(names[n])) | $c | $(pct)% |"
        end for n ∈ NUCLEOTIDES
    ]
    md"""
    **Length:** $(total) nucleotide(s)

    | Nucleotide | Count | Share |
    | :--- | ---: | ---: |
    $(join(rows, "\n"))
    """
catch err
    if err isa DomainError
        md"**Invalid strand:** `DomainError` on character `$(repr(err.val))` — $(err.msg)."
    else
        rethrow()
    end
end

# ╔═╡ 44444444-4444-4444-8444-444444444408
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444409
begin
    @testset "Core counts" begin
        @test count_nucleotides("") == Dict('A' => 0, 'C' => 0, 'G' => 0, 'T' => 0)
        @test count_nucleotides("GGGGGGG") == Dict('A' => 0, 'C' => 0, 'G' => 7, 'T' => 0)
        @test count_nucleotides(
            "AGCTTTTCATTCTGACTGCAACGGGCAATATGTCTCTGTGTGGATTAAAAAAAGAGTGTCTGATAGCAGC",
        ) == Dict('A' => 20, 'C' => 12, 'G' => 17, 'T' => 21)
        @test count_nucleotides("GGGttttttgggGGaaaa") ==
              Dict('A' => 4, 'C' => 0, 'G' => 8, 'T' => 6)
    end

    @testset "Validation & edge cases" begin
        @test count_nucleotides("") isa Dict{Char,Int}
        @test count_nucleotides(SubString("ZZACGTZZ", 3, 6)) ==
              Dict('A' => 1, 'C' => 1, 'G' => 1, 'T' => 1)
        err = try
            count_nucleotides("ACGU")
            nothing
        catch e
            e
        end
        @test err isa DomainError && err.val == 'U'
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
