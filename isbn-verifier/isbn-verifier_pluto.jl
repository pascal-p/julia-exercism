### A Pluto.jl notebook ###
# v0.20.4

using Markdown
using InteractiveUtils

# This Pluto notebook uses @bind for interactivity. When running this notebook outside of Pluto, the following 'mock version' of @bind gives bound variables a default value (instead of an error).
function @bind(def, element)
    quote
        local iv = try
            Base.loaded_modules[Base.PkgId(
                Base.UUID("6e696c72-6542-2067-7265-42206c756150"),
                "AbstractPlutoDingetjes",
            )].Bonds.initial_value
        catch
            b -> missing
        end
        local el = $(esc(element))
        global $(esc(def)) = Core.applicable(Base.get, el) ? Base.get(el) : iv(el)
        el
    end
end

# ╔═╡ 33333333-3333-3333-3333-333333333301
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ 33333333-3333-3333-3333-333333333302
md"""
# ISBN Verifier

Interactive Pluto notebook for the Exercism **ISBN Verifier** exercise (`ISBN` & `ISBN13 <: AbstractISBN <: AbstractString`).
"""

# ╔═╡ 33333333-3333-3333-3333-333333333303
include("isbn-verifier.jl")

# ╔═╡ 33333333-3333-3333-3333-333333333304
md"""
## Interactive Explorer

- **Candidate ISBN / ISBN-13:** $(@bind candidate_isbn TextField((24, 1); default = "3-598-21507-X"))
- **Prefix for generator:** $(@bind prefix_str TextField((20, 1); default = "02314567"))
"""

# ╔═╡ 33333333-3333-3333-3333-333333333305
let
    v10 = isvalid(ISBN, candidate_isbn)
    v13 = isvalid(ISBN13, candidate_isbn)
    formatted = if v10
        sprint(show, ISBN(candidate_isbn)) *
        " (ISBN-13: " *
        sprint(show, ISBN13(ISBN(candidate_isbn))) *
        ")"
    elseif v13
        sprint(show, ISBN13(candidate_isbn))
    else
        "—"
    end

    gen10 = try
        sprint(show, build_isbn10_from_prefix(prefix_str))
    catch e
        "Invalid prefix ($(sprint(showerror, e)))"
    end
    gen13 = try
        sprint(show, build_isbn13_from_prefix(prefix_str))
    catch e
        "Invalid prefix ($(sprint(showerror, e)))"
    end

    md"""
    | Check | Result |
    | :--- | :--- |
    | Valid `ISBN` (ISBN-10)? | $(v10 ? "✅ Yes" : "❌ No") |
    | Valid `ISBN13`? | $(v13 ? "✅ Yes" : "❌ No") |
    | Formatted | `$(formatted)` |
    | Generated `ISBN` from `$(repr(prefix_str))` | `$(gen10)` |
    | Generated `ISBN13` from `$(repr(prefix_str))` | `$(gen13)` |
    """
end

# ╔═╡ 33333333-3333-3333-3333-333333333306
md"""
## Core Test Suite
"""

# ╔═╡ 33333333-3333-3333-3333-333333333307
@testset "ISBN Verifier Core Checks" begin
    @test ISBN <: AbstractString
    @test ISBN13 <: AbstractString
    @test Base.isvalid(ISBN, "3-598-21508-8")
    @test Base.isvalid(ISBN, "3-598-21507-X")
    @test !Base.isvalid(ISBN, "9780306406157")
    @test !Base.isvalid(ISBN13, "3-598-21508-8")
    @test Base.isvalid(ISBN13, "978-0-306-40615-7")
    @test string(isbn"3-598-21508-8") == "3598215088"
    @test sprint(Base.show, isbn"3-598-21508-8") == "3-598-21508-8"
    @test collect(isbn"3-598-21508-8") == collect("3598215088")
    @test build_isbn10_from_prefix("023145678") isa ISBN
    @test build_isbn13_from_prefix("667678999") isa ISBN13
end

# ╔═╡ Cell order:
# ╟─33333333-3333-3333-3333-333333333302
# ╠═33333333-3333-3333-3333-333333333301
# ╠═33333333-3333-3333-3333-333333333303
# ╟─33333333-3333-3333-3333-333333333304
# ╟─33333333-3333-3333-3333-333333333305
# ╟─33333333-3333-3333-3333-333333333306
# ╠═33333333-3333-3333-3333-333333333307
