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
# Minesweeper

Add adjacent mine counts to a Minesweeper board composed of blank spaces (`' '`) and mines (`'*'`), leaving squares with zero adjacent mines blank.
"""

# ╔═╡ 44444444-4444-4444-8444-444444444403
md"""
## Solution (`minesweeper.jl`)
"""

# ╔═╡ 44444444-4444-4444-8444-444444444404
include("minesweeper.jl")

# ╔═╡ 44444444-4444-4444-8444-444444444405
md"""
## Interactive Explorer
"""

# ╔═╡ 44444444-4444-4444-8444-444444444406
@bind selected_board PlutoUI.Select(
    [
        "README example (5×4)" => [" * * ", "  *  ", "  *  ", "     "],
        "Cross (5×5)" => ["  *  ", "  *  ", "*****", "  *  ", "  *  "],
        "Large minefield (6×6)" =>
            [" *  * ", "  *   ", "    * ", "   * *", " *  * ", "      "],
        "Surrounded space (3×3)" => ["***", "* *", "***"],
        "Horizontal line (5×1)" => [" * * "],
    ];
    default = [" * * ", "  *  ", "  *  ", "     "],
)

# ╔═╡ 44444444-4444-4444-8444-444444444407
begin
    annotated = annotate(selected_board)
    render(board) = join([replace(row, ' ' => '·') for row ∈ board], "\n")
    md"""
    **Input** (`' '` shown as `·`):

    ```text
    $(render(selected_board))
    ```

    **Annotated Output**:

    ```text
    $(render(annotated))
    ```
    """
end

# ╔═╡ 44444444-4444-4444-8444-444444444408
md"""
## Test Suite
"""

# ╔═╡ 44444444-4444-4444-8444-444444444409
begin
    @testset "Core boards" begin
        @test annotate(String[]) == String[]
        @test annotate([""]) == [""]
        @test annotate(["   ", " * ", "   "]) == ["111", "1*1", "111"]
        @test annotate(["***", "* *", "***"]) == ["***", "*8*", "***"]
        @test annotate([" * * ", "  *  ", "  *  ", "     "]) ==
              ["1*3*1", "13*31", " 2*2 ", " 111 "]
    end

    @testset "Contracts & invalid inputs" begin
        board = [" * ", "   "]
        out = annotate(board)
        @test out !== board
        @test board == [" * ", "   "]
        @test_throws ArgumentError annotate(["", " "])
        @test_throws ArgumentError annotate([" *1"])
        @test_throws ArgumentError annotate([1, 2])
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
