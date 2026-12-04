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

# ╔═╡ 44444444-4444-4444-4444-444444444401
begin
    import Pkg
    Pkg.activate(dirname(@__DIR__))
    using Test
    using PlutoUI
end

# ╔═╡ 44444444-4444-4444-4444-444444444402
md"""
# Accumulate

Interactive Pluto notebook for the Exercism **Accumulate** exercise.

Applies any binary operator (`op(x, x)`) or unary function (`op(x)`) across a collection via broadcasting, returning a fresh collection.
"""

# ╔═╡ 44444444-4444-4444-4444-444444444403
include("accumulate.jl")

# ╔═╡ 44444444-4444-4444-4444-444444444404
md"""
## Interactive Explorer

- **Upper bound $n$ (`1:n`):** $(@bind n_max Slider(1:15; default = 6, show_value = true))
- **Operation:** $(@bind op_name Select(["*" => "x * x (*)", "+" => "x + x (+)", "^" => "x ^ x (^)", "isodd" => "isodd(x)", "x -> x^2 + 1" => "x -> x^2 + 1"]))
"""

# ╔═╡ 44444444-4444-4444-4444-444444444405
let
    ops =
        Dict("*" => *, "+" => +, "^" => ^, "isodd" => isodd, "x -> x^2 + 1" => x -> x^2 + 1)
    op = ops[op_name]
    res = accumulate(1:n_max, op)
    md"""
    - **Input:** `1:$(n_max)`
    - **Result:** `$(res)`
    """
end

# ╔═╡ 44444444-4444-4444-4444-444444444406
md"""
## Core Test Suite
"""

# ╔═╡ 44444444-4444-4444-4444-444444444407
@testset "Accumulate Core Checks" begin
    @test accumulate(1:5, *) == [1, 4, 9, 16, 25]
    @test accumulate(1:4, +) == [2, 4, 6, 8]
    @test accumulate(["a", "b"], uppercase) == ["A", "B"]
    @test accumulate([1, 2, 3], x -> x^2 + 1) == [2, 5, 10]
    let v = Int[]
        @test accumulate(v, *) !== v
    end
    @test_throws MethodError accumulate([1, 2], :not_an_op)
end

# ╔═╡ Cell order:
# ╟─44444444-4444-4444-4444-444444444402
# ╠═44444444-4444-4444-4444-444444444401
# ╠═44444444-4444-4444-4444-444444444403
# ╟─44444444-4444-4444-4444-444444444404
# ╟─44444444-4444-4444-4444-444444444405
# ╟─44444444-4444-4444-4444-444444444406
# ╠═44444444-4444-4444-4444-444444444407
