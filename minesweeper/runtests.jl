using Test

include("minesweeper.jl")

@testset "no rows" begin
    @test annotate([]) == []
end

@testset "no columns" begin
    @test annotate([""]) == [""]
end

@testset "no mines" begin
    minefield = ["   ", "   ", "   "]
    out = ["   ", "   ", "   "]
    @test annotate(minefield) == out
end

@testset "minefield only mines" begin
    minefield = ["***", "***", "***"]
    out = ["***", "***", "***"]
    @test annotate(minefield) == out
end

@testset "mine surrounded by spaces" begin
    minefield = ["   ", " * ", "   "]
    out = ["111", "1*1", "111"]
    @test annotate(minefield) == out
end

@testset "space surrounded by mines" begin
    minefield = ["***", "* *", "***"]
    out = ["***", "*8*", "***"]
    @test annotate(minefield) == out
end

@testset "horizontal line" begin
    minefield = [" * * "]
    out = ["1*2*1"]
    @test annotate(minefield) == out
end

@testset "horizontal line mines at edges" begin
    minefield = ["*   *"]
    out = ["*1 1*"]
    @test annotate(minefield) == out
end

@testset "vertical line" begin
    minefield = [" ", "*", " ", "*", " "]
    out = ["1", "*", "2", "*", "1"]
    @test annotate(minefield) == out
end

@testset "vertical line mines at edges" begin
    minefield = ["*", " ", " ", " ", "*"]
    out = ["*", "1", " ", "1", "*"]
    @test annotate(minefield) == out
end

@testset "cross" begin
    minefield = ["  *  ", "  *  ", "*****", "  *  ", "  *  "]
    out = [" 2*2 ", "25*52", "*****", "25*52", " 2*2 "]
    @test annotate(minefield) == out
end

@testset "large minefield" begin
    minefield = [" *  * ", "  *   ", "    * ", "   * *", " *  * ", "      "]
    out = ["1*22*1", "12*322", " 123*2", "112*4*", "1*22*2", "111111"]
    @test annotate(minefield) == out
end

@testset "empty and single-cell boards" begin
    empty_str = String[]
    res_empty = annotate(empty_str)
    @test res_empty == String[]
    @test res_empty isa Vector{String}
    @test res_empty !== empty_str

    res_any = annotate([])
    @test res_any == String[]
    @test res_any isa Vector{String}

    single_empty_row = [""]
    res_row = annotate(single_empty_row)
    @test res_row == [""]
    @test res_row isa Vector{String}
    @test res_row !== single_empty_row

    multi_empty_rows = ["", ""]
    @test annotate(multi_empty_rows) == ["", ""]

    @test annotate([" "]) == [" "]
    @test annotate(["*"]) == ["*"]
end

@testset "non-aliasing and non-mutation" begin
    minefield = [" * ", "   "]
    orig = copy(minefield)
    out = annotate(minefield)
    @test out == ["1*1", "111"]
    @test out !== minefield
    @test minefield == orig

    all_spaces = ["   ", "   "]
    out_spaces = annotate(all_spaces)
    @test out_spaces == all_spaces
    @test out_spaces !== all_spaces

    all_mines = ["***", "***"]
    out_mines = annotate(all_mines)
    @test out_mines == all_mines
    @test out_mines !== all_mines
end

@testset "AbstractVector and SubString inputs" begin
    board = [" * * ", "  *  ", "  *  ", "     "]
    view_board = @view board[1:4]
    out = annotate(view_board)
    @test out == ["1*3*1", "13*31", " 2*2 ", " 111 "]
    @test out isa Vector{String}

    subs = split(" * , * ", ",")
    @test subs isa Vector{SubString{String}}
    out_subs = annotate(subs)
    @test out_subs == ["2*2", "2*2"]
    @test out_subs isa Vector{String}
end

@testset "invalid inputs" begin
    @test_throws ArgumentError annotate(["  ", " "])
    @test_throws ArgumentError annotate(["", " "])
    @test_throws ArgumentError annotate(["*", "**"])
    @test_throws ArgumentError annotate(["a"])
    @test_throws ArgumentError annotate([" *1"])
    @test_throws ArgumentError annotate(["\t"])
    @test_throws ArgumentError annotate(["·"])
    @test_throws ArgumentError annotate([1, 2])
    @test_throws MethodError annotate(42)
end
