push!(LOAD_PATH, "./src")

using Test, Documenter
using YaGo

# DocMeta.setdocmeta!(YaGo, :DocTestSetup, :(using YaGo); recursive=true)
# makedocs(modules=[YaGo])
# doctest(YaGo)

include("./src/go_counting.jl")


# @testset "YaGo" begin
#   doctest(YaGo; manual = false)
#   # other tests & testsets
# end

@testset "territory" begin
    board = GoBoard(["  B  ", " B B ", "B W B", " W W ", "  W  "])

    @test territory(board, 3, 1) == (NONE, Set())
    @test territory(board, 3, 4) == (WHITE, Set([Point(3, 4)]))
    @test territory(board, 1, 2) == (BLACK, Set([Point(1, 1), Point(1, 2), Point(2, 1)]))
    @test territory(board, 3, 4) == (WHITE, Set([Point(3, 4)]))
    @test territory(board, 2, 5) == (NONE, Set([Point(1, 4), Point(1, 5), Point(2, 5)]))
    @test territory(board, 5, 5) == (NONE, Set([Point(5, 4), Point(4, 5), Point(5, 5)]))
    @test territory(board, 3, 3) == (NONE, Set())
end

@testset "territory exception" begin
    board = GoBoard(["  B  ", " B B ", "B W B", " W W ", "  W  "])

    @test_throws ArgumentError territory(board, -1, 1)
    @test_throws ArgumentError territory(board, 0, 1)
    @test_throws ArgumentError territory(board, 1, 0)
    @test_throws ArgumentError territory(board, 6, 1)
    @test_throws ArgumentError territory(board, 0, -1)
    @test_throws ArgumentError territory(board, 1, 10)
    @test_throws ArgumentError territory(board, 300, 1)
    @test_throws ArgumentError territory(board, 1, 300)
end

@testset "edge cases" begin
    @testset "single empty cell between black and white" begin
        board = GoBoard(["B W"])
        @test territory(board, 2, 1) == (NONE, Set([Point(2, 1)]))
        hres = territories(board)
        @test hres[BLACK] == Set{Point}()
        @test hres[WHITE] == Set{Point}()
        @test hres[NONE] == Set([Point(2, 1)])
    end

    @testset "contested territory (black seen before white)" begin
        board = GoBoard(["B  W"])
        @test territory(board, 2, 1) == (NONE, Set([Point(2, 1), Point(3, 1)]))
        @test territory(board, 3, 1) == (NONE, Set([Point(2, 1), Point(3, 1)]))
    end

    @testset "contested territory with multiple white and black borders" begin
        board = GoBoard(["WWW", "W W", "B W"])
        @test territory(board, 2, 2) == (NONE, Set([Point(2, 2), Point(2, 3)]))
        hres = territories(board)
        @test hres[BLACK] == Set{Point}()
        @test hres[WHITE] == Set{Point}()
        @test hres[NONE] == Set([Point(2, 2), Point(2, 3)])
    end

    @testset "completely empty 2x2 board" begin
        board = GoBoard(["  ", "  "])
        expected = Set([Point(1, 1), Point(2, 1), Point(1, 2), Point(2, 2)])
        @test territory(board, 1, 1) == (NONE, expected)
        hres = territories(board)
        @test hres[BLACK] == Set{Point}()
        @test hres[WHITE] == Set{Point}()
        @test hres[NONE] == expected
    end

    @testset "full board with no empty cells" begin
        board = GoBoard(["BW", "WB"])
        @test territory(board, 1, 1) == (NONE, Set{Point}())
        hres = territories(board)
        @test hres[BLACK] == Set{Point}()
        @test hres[WHITE] == Set{Point}()
        @test hres[NONE] == Set{Point}()
    end

    @testset "invalid boards" begin
        @test_throws ArgumentError GoBoard(String[])
        @test_throws ArgumentError GoBoard([""])
        @test_throws ArgumentError GoBoard(["  ", "B"])
        @test_throws ArgumentError GoBoard([" X "])
    end
end


@testset "territories" begin
    @testset "1 cell board" begin
        board = GoBoard([" "])
        hres = territories(board)

        @test hres[BLACK] == Set{Point}()
        @test hres[WHITE] == Set{Point}()
        @test hres[NONE] == Set{Point}([Point(TT(1), TT(1))])
    end

    @testset "rectangular board 2x4" begin
        board = GoBoard([" BW ", " BW "])
        hres = territories(board)

        @test hres[BLACK] == Set{Point}([Point(TT(1), TT(1)), Point(TT(1), TT(2))])
        @test hres[WHITE] == Set{Point}([Point(TT(4), TT(1)), Point(TT(4), TT(2))])
        @test hres[NONE] == Set{Point}()
    end

    @testset "rectangular board 1x3" begin
        board = GoBoard([" W "])
        hres = territories(board)

        @test hres[BLACK] == Set{Point}()
        @test hres[WHITE] == Set{Point}([Point(TT(1), TT(1)), Point(TT(3), TT(1))])
        @test hres[NONE] == Set{Point}()
    end

    @testset "multi territories on square board" begin
        board = GoBoard(["  B  ", " B B ", "B W B", " W W ", "  W  "])
        hres = territories(board)

        @test hres[BLACK] == Set{Point}([
            Point(TT(1), TT(1)),
            Point(TT(1), TT(2)),
            Point(TT(2), TT(1)),
            Point(TT(4), TT(1)),
            Point(TT(5), TT(1)),
            Point(TT(5), TT(2)),
        ])
        @test hres[WHITE] == Set{Point}([Point(TT(3), TT(4))])
        @test hres[NONE] == Set{Point}([
            Point(TT(1), TT(4)),
            Point(TT(1), TT(5)),
            Point(TT(2), TT(5)),
            Point(TT(4), TT(5)),
            Point(TT(5), TT(4)),
            Point(TT(5), TT(5)),
            Point(TT(3), TT(2)),
            Point(TT(2), TT(3)),
            Point(TT(4), TT(3)),
        ])
    end
end
