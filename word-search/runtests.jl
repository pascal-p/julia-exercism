using Test

include("word-search.jl")

@testset "single line grids" begin

    @testset "Should accept an initial game grid" begin
        grid = ["jefblpepre"]
        ws = WordSearch(grid)

        @test typeof(ws) == WordSearch
    end

    @testset "can accept a target search word" begin
        grid = ["jefblpepre"]
        ws = WordSearch(grid)

        @test find(ws, ["glasnost"]) === nothing
    end

    @testset "should locate a word written left to right" begin
        grid = ["clojurermt"]
        expected = Dict{Symbol,NT_RANGE}(:clojure => (_start = (1, 1), _end = (1, 7)))
        ws = WordSearch(grid)

        @test find(ws, ["clojure"]) == expected
    end

    @testset "can locate a left to right word in a different position" begin
        grid = ["mtclojurer"]
        expected = Dict{Symbol,NT_RANGE}(:clojure => (_start = (1, 3), _end = (1, 9)))
        ws = WordSearch(grid)

        @test find(ws, ["clojure"]) == expected
    end

    @testset "can locate a different left to right word" begin
        grid = ["coffeelplx"]
        expected = Dict{Symbol,NT_RANGE}(:coffee => (_start = (1, 1), _end = (1, 6)))
        ws = WordSearch(grid)

        @test find(ws, ["coffee"]) == expected
    end

    @testset "can locate that different left to right word in a different position" begin
        grid = ["xcoffeezlp"]
        expected = Dict{Symbol,NT_RANGE}(:coffee => (_start = (1, 2), _end = (1, 7)))
        ws = WordSearch(grid)

        @test find(ws, ["coffee"]) == expected
    end
end

@testset "multiline grids" begin
    @testset "can locate a left to right word in a two line grid" begin
        grid = ["jefblpepre", "clojurermt"]
        expected = Dict{Symbol,NT_RANGE}(:clojure => (_start = (2, 1), _end = (2, 7)))
        ws = WordSearch(grid)

        @test find(ws, ["clojure"]) == expected
    end

    @testset "can locate a left to right word in a different position in a two line grid" begin
        grid = ["jefblpepre", "tclojurerm"]
        expected = Dict{Symbol,NT_RANGE}(:clojure => (_start = (2, 2), _end = (2, 8)))
        ws = WordSearch(grid)

        @test find(ws, ["clojure"]) == expected
    end

    @testset "can locate a left to right word in a three line grid" begin
        grid = ["camdcimgtc", "jefblpepre", "clojurermt"]
        expected = Dict{Symbol,NT_RANGE}(:clojure => (_start = (3, 1), _end = (3, 7)))
        ws = WordSearch(grid)

        @test find(ws, ["clojure"]) == expected
    end

    @testset "can locate a left to right word in a ten line grid" begin
        grid = [
            "jefblpepre",
            "camdcimgtc",
            "oivokprjsm",
            "pbwasqroua",
            "rixilelhrs",
            "wolcqlirpc",
            "screeaumgr",
            "alxhpburyi",
            "jalaycalmp",
            "clojurermt",
        ]
        expected = Dict{Symbol,NT_RANGE}(:clojure => (_start = (10, 1), _end = (10, 7)))
        ws = WordSearch(grid)

        @test find(ws, ["clojure"]) == expected
    end

    @testset "can locate a left to right word in a different position in a ten line grid" begin
        grid = [
            "jefblpepre",
            "camdcimgtc",
            "oivokprjsm",
            "pbwasqroua",
            "rixilelhrs",
            "wolcqlirpc",
            "screeaumgr",
            "alxhpburyi",
            "clojurermt",
            "jalaycalmp",
        ]
        expected = Dict{Symbol,NT_RANGE}(:clojure => (_start = (9, 1), _end = (9, 7)))
        ws = WordSearch(grid)

        @test find(ws, ["clojure"]) == expected
    end

    @testset "can locate a different left to right word in a ten line grid" begin
        grid = [
            "jefblpepre",
            "camdcimgtc",
            "oivokprjsm",
            "pbwasqroua",
            "rixilelhrs",
            "wolcqlirpc",
            "screeaumgr",
            "alxhpburyi",
            "clojurermt",
            "jalaycalmp",
        ]
        expected = Dict{Symbol,NT_RANGE}(:scree => (_start = (7, 1), _end = (7, 5)))
        ws = WordSearch(grid)

        @test find(ws, ["scree"]) == expected
    end
end

@testset "can find multiple words" begin

    @testset "can find two words written left to right" begin
        grid = [
            "aefblpepre",
            "camdcimgtc",
            "oivokprjsm",
            "pbwasqroua",
            "rixilelhrs",
            "wolcqlirpc",
            "screeaumgr",
            "alxhpburyi",
            "jalaycalmp",
            "clojurermt",
            "xjavamtzlp",
        ]
        expected = Dict{Symbol,NT_RANGE}(
            :clojure => (_start = (10, 1), _end = (10, 7)),
            :java => (_start = (11, 2), _end = (11, 5)),
        )
        ws = WordSearch(grid)

        @test find(ws, ["clojure", "java"]) == expected
    end
end

@testset "different directions" begin

    @testset "should locate a single word written right to left" begin
        grid = ["rixilelhrs"]

        expected = Dict{Symbol,NT_RANGE}(:elixir => (_start = (1, 6), _end = (1, 1)))
        ws = WordSearch(grid)

        @test find(ws, ["elixir"]) == expected
    end

    @testset "should locate multiple words written in different horizontal directions" begin
        grid = [
            "jefblpepre",
            "camdcimgtc",
            "oivokprjsm",
            "pbwasqroua",
            "rixilelhrs",
            "wolcqlirpc",
            "screeaumgr",
            "alxhpburyi",
            "jalaycalmp",
            "clojurermt",
        ]
        expected = Dict{Symbol,NT_RANGE}(
            :clojure => (_start = (10, 1), _end = (10, 7)),
            :elixir => (_start = (5, 6), _end = (5, 1)),
        )
        ws = WordSearch(grid)

        @test find(ws, ["clojure", "elixir"]) == expected
    end
end

@testset "vertical directions" begin
    @testset "should locate words written top to bottom" begin
        grid = [
            "jefblpepre",
            "camdcimgtc",
            "oivokprjsm",
            "pbwasqroua",
            "rixilelhrs",
            "wolcqlirpc",
            "screeaumgr",
            "alxhpburyi",
            "jalaycalmp",
            "clojurermt",
        ]
        expected = Dict{Symbol,NT_RANGE}(
            :clojure => (_start = (10, 1), _end = (10, 7)),
            :elixir => (_start = (5, 6), _end = (5, 1)),
            :ecmascript => (_start = (1, 10), _end = (10, 10)),
        )
        ws = WordSearch(grid)

        @test find(ws, ["clojure", "elixir", "ecmascript"]) == expected
    end

    @testset "should locate words written bottom to top" begin
        grid = [
            "jefblpepre",
            "camdcimgtc",
            "oivokprjsm",
            "pbwasqroua",
            "rixilelhrs",
            "wolcqlirpc",
            "screeaumgr",
            "alxhpburyi",
            "jalaycalmp",
            "clojurermt",
        ]
        expected = Dict{Symbol,NT_RANGE}(
            :clojure => (_start = (10, 1), _end = (10, 7)),
            :elixir => (_start = (5, 6), _end = (5, 1)),
            :ecmascript => (_start = (1, 10), _end = (10, 10)),
            :rust => (_start = (5, 9), _end = (2, 9)),
        )
        ws = WordSearch(grid)

        @test find(ws, ["clojure", "elixir", "ecmascript", "rust"]) == expected
    end

    @testset "should locate words written top left to bottom right" begin
        grid = [
            "jefblpepre",
            "camdcimgtc",
            "oivokprjsm",
            "pbwasqroua",
            "rixilelhrs",
            "wolcqlirpc",
            "screeaumgr",
            "alxhpburyi",
            "jalaycalmp",
            "clojurermt",
        ]
        expected = Dict{Symbol,NT_RANGE}(
            :clojure => (_start = (10, 1), _end = (10, 7)),
            :elixir => (_start = (5, 6), _end = (5, 1)),
            :ecmascript => (_start = (1, 10), _end = (10, 10)),
            :rust => (_start = (5, 9), _end = (2, 9)),
            :java => (_start = (1, 1), _end = (4, 4)),
        )
        ws = WordSearch(grid)

        @test find(ws, ["clojure", "elixir", "ecmascript", "rust", "java"]) == expected
    end

    @testset "should locate words written bottom right to top left" begin
        grid = [
            "jefblpepre",
            "camdcimgtc",
            "oivokprjsm",
            "pbwasqroua",
            "rixilelhrs",
            "wolcqlirpc",
            "screeaumgr",
            "alxhpburyi",
            "jalaycalmp",
            "clojurermt",
        ]
        expected = Dict{Symbol,NT_RANGE}(
            :clojure => (_start = (10, 1), _end = (10, 7)),
            :elixir => (_start = (5, 6), _end = (5, 1)),
            :ecmascript => (_start = (1, 10), _end = (10, 10)),
            :rust => (_start = (5, 9), _end = (2, 9)),
            :java => (_start = (1, 1), _end = (4, 4)),
            :lua => (_start = (9, 8), _end = (7, 6)),
        )
        ws = WordSearch(grid)

        @test find(ws, ["clojure", "elixir", "ecmascript", "rust", "java", "lua"]) ==
              expected
    end

    @testset "should locate words written bottom left to top right" begin
        grid = [
            "jefblpepre",
            "camdcimgtc",
            "oivokprjsm",
            "pbwasqroua",
            "rixilelhrs",
            "wolcqlirpc",
            "screeaumgr",
            "alxhpburyi",
            "jalaycalmp",
            "clojurermt",
        ]
        expected = Dict{Symbol,NT_RANGE}(
            :clojure => (_start = (10, 1), _end = (10, 7)),
            :elixir => (_start = (5, 6), _end = (5, 1)),
            :ecmascript => (_start = (1, 10), _end = (10, 10)),
            :rust => (_start = (5, 9), _end = (2, 9)),
            :java => (_start = (1, 1), _end = (4, 4)),
            :lua => (_start = (9, 8), _end = (7, 6)),
            :lisp => (_start = (6, 3), _end = (3, 6)),
        )
        ws = WordSearch(grid)

        @test find(
            ws,
            ["clojure", "elixir", "ecmascript", "rust", "java", "lua", "lisp"],
        ) == expected
    end

    @testset "should locate words written top right to bottom left" begin
        grid = [
            "jefblpepre",
            "camdcimgtc",
            "oivokprjsm",
            "pbwasqroua",
            "rixilelhrs",
            "wolcqlirpc",
            "screeaumgr",
            "alxhpburyi",
            "jalaycalmp",
            "clojurermt",
        ]
        expected = Dict{Symbol,NT_RANGE}(
            :clojure => (_start = (10, 1), _end = (10, 7)),
            :elixir => (_start = (5, 6), _end = (5, 1)),
            :ecmascript => (_start = (1, 10), _end = (10, 10)),
            :rust => (_start = (5, 9), _end = (2, 9)),
            :java => (_start = (1, 1), _end = (4, 4)),
            :lua => (_start = (9, 8), _end = (7, 6)),
            :lisp => (_start = (6, 3), _end = (3, 6)),
            :ruby => (_start = (6, 8), _end = (9, 5)),
        )
        ws = WordSearch(grid)

        @test find(
            ws,
            ["clojure", "elixir", "ecmascript", "rust", "java", "lua", "lisp", "ruby"],
        ) == expected
    end
end

@testset "edge cases" begin
    @testset "non-square rectangular grid: top-right to bottom-left (tall grid)" begin
        # 5x3 grid: "cat" along (3,3) -> (4,2) -> (5,1)
        grid = ["xxx", "xxx", "xxc", "xax", "txx"]
        ws = WordSearch(grid)
        @test find(ws, ["cat"]) ==
              Dict{Symbol,NT_RANGE}(:cat => (_start = (3, 3), _end = (5, 1)))
    end

    @testset "non-square rectangular grid: top-right to bottom-left bounds (wide grid)" begin
        # 2x5 grid: partial match "ca" at (1,5)->(2,4) must not throw BoundsError when checking row 3
        grid = ["xxxxc", "xxxax"]
        ws = WordSearch(grid)
        @test find(ws, ["cat"]) === nothing
    end

    @testset "single-character word" begin
        grid = ["abc", "def"]
        ws = WordSearch(grid)
        @test find(ws, ["e"]) ==
              Dict{Symbol,NT_RANGE}(:e => (_start = (2, 2), _end = (2, 2)))
        @test find(ws, ["z"]) === nothing
    end

    @testset "two-character word and word longer than grid" begin
        grid = ["ab", "cd"]
        ws = WordSearch(grid)
        @test find(ws, ["ad", "bc", "abcd"]) == Dict{Symbol,NT_RANGE}(
            :ad => (_start = (1, 1), _end = (2, 2)),
            :bc => (_start = (1, 2), _end = (2, 1)),
        )
    end

    @testset "empty word and empty word list" begin
        grid = ["abc", "def"]
        ws = WordSearch(grid)
        @test find(ws, String[]) === nothing
        @test find(ws, [""]) === nothing
        @test find(ws, ["", "abc"]) ==
              Dict{Symbol,NT_RANGE}(:abc => (_start = (1, 1), _end = (1, 3)))
    end

    @testset "empty or ragged grid" begin
        @test_throws ArgumentError WordSearch(String[])
        @test_throws ArgumentError WordSearch([""])
        @test_throws ArgumentError WordSearch(["abc", "de"])
    end

    @testset "Unicode characters in grid and words" begin
        grid = ["αβγδ", "έζηθ", "ικλμ"]
        ws = WordSearch(grid)
        @test find(ws, ["αζλ", "θγ"]) == Dict{Symbol,NT_RANGE}(
            :αζλ => (_start = (1, 1), _end = (3, 3)),
            :θγ => (_start = (2, 4), _end = (1, 3)),
        )
    end

    @testset "SubString inputs and false starts" begin
        grid = split("ababa\nabcda\naaaaa", "\n")
        ws = WordSearch(grid)
        @test find(ws, [SubString("xabcdy", 2, 5)]) ==
              Dict{Symbol,NT_RANGE}(:abcd => (_start = (2, 1), _end = (2, 4)))
    end
end
