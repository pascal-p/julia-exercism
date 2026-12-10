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
# OCR Numbers

Recognize 3×4 ASCII-art grids of pipes (`|`), underscores (`_`), and spaces as decimal digits (`0`–`9`), returning `?` for unrecognizable cells and joining multiple 4-row bands with commas.
"""

# ╔═╡ 88888888-8888-4888-8888-888888888803
md"""
## Solution (`ocr_numbers.jl`)
"""

# ╔═╡ 88888888-8888-4888-8888-888888888804
include("ocr_numbers.jl")

# ╔═╡ 88888888-8888-4888-8888-888888888805
md"""
## Interactive Explorer
"""

# ╔═╡ 88888888-8888-4888-8888-888888888806
@bind strategy_choice PlutoUI.Select(
    [
        PartitionStrategy() => "Option A: PartitionStrategy (Iterators.partition + zip)",
        NextIndStrategy() => "Option B: NextIndStrategy (nextind + SubString)",
    ];
    default = PartitionStrategy(),
)

# ╔═╡ 88888888-8888-4888-8888-888888888807
begin
    const PRESETS = Dict(
        "All digits (1234567890)" => [
            "    _  _     _  _  _  _  _  _ ",
            "  | _| _||_||_ |_   ||_||_|| |",
            "  ||_  _|  | _||_|  ||_| _||_|",
            "                              ",
        ],
        "Multi-line (123,456,789)" => [
            "    _  _ ",
            "  | _| _|",
            "  ||_  _|",
            "         ",
            "    _  _ ",
            "|_||_ |_ ",
            "  | _||_|",
            "         ",
            " _  _  _ ",
            "  ||_||_|",
            "  ||_| _|",
            "         ",
        ],
        "Garbled sequence (11?10?1?0)" => [
            "       _     _           _ ",
            "  |  || |  || |     || || |",
            "  |  | _|  ||_|  |  ||_||_|",
            "                           ",
        ],
        "UTF-8 garbled (?0)" => [" _  _ ", "|é|| |", "|_||_|", "      "],
    )
    @bind preset_name PlutoUI.Select(
        [
            "All digits (1234567890)",
            "Multi-line (123,456,789)",
            "Garbled sequence (11?10?1?0)",
            "UTF-8 garbled (?0)",
        ];
        default = "Multi-line (123,456,789)",
    )
end

# ╔═╡ 88888888-8888-4888-8888-888888888808
begin
    grid = PRESETS[preset_name]
    decoded = convert(grid, strategy_choice)
    grid_display = join(grid, '\n')
    md"""
    - **Strategy:** `$(typeof(strategy_choice))`
    - **Decoded output:** `$(decoded)`

    ```text
    $(grid_display)
    ```
    """
end

# ╔═╡ 88888888-8888-4888-8888-888888888809
md"""
## Test Suite
"""

# ╔═╡ 88888888-8888-4888-8888-888888888810
begin
    @testset "Strategy: $(typeof(strat))" for strat in
                                              (PartitionStrategy(), NextIndStrategy())
        @test convert([" _ ", "| |", "|_|", "   "], strat) == "0"
        @test convert(PRESETS["All digits (1234567890)"], strat) == "1234567890"
        @test convert(PRESETS["Multi-line (123,456,789)"], strat) == "123,456,789"
        @test convert(PRESETS["Garbled sequence (11?10?1?0)"], strat) == "11?10?1?0"
        @test convert(PRESETS["UTF-8 garbled (?0)"], strat) == "?0"
        @test convert(split(" _ \n| |\n|_|\n   ", '\n'), strat) == "0"
        @test_throws ArgumentError convert(String[], strat)
        @test_throws ArgumentError convert([" _    ", "| |", "|_|", "   "], strat)
        @test_throws ArgumentError convert([" _ ", "| |", "   "], strat)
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
