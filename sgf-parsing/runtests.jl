using Test

include("sgf_parsing.jl")

@testset "SGF Parsing" begin
    @testset "Invalid inputs" begin
        @test_throws ArgumentError parse_sgf("")
        @test_throws ArgumentError parse_sgf("()")
        @test_throws ArgumentError parse_sgf(";")
        @test_throws ArgumentError parse_sgf("(;A)")
        @test_throws ArgumentError parse_sgf("(;a)")
        @test_throws ArgumentError parse_sgf("(;a[b])")
        @test_throws ArgumentError parse_sgf("(;Aa[b])")
        @test_throws ArgumentError parse_sgf("(;A[b]")
        @test_throws ArgumentError parse_sgf("(;A[b")
        @test_throws ArgumentError parse_sgf("(;A[b\\")
        @test_throws ArgumentError parse_sgf("(;A[b]))")
        @test_throws ArgumentError parse_sgf("(;A[b])(;C[d])")
        @test_throws ArgumentError parse_sgf("(;A[b]A[c])")
        @test_throws ArgumentError parse_sgf("(;A[b]())")
    end

    @testset "Basic nodes and properties" begin
        @test parse_sgf("(;)") == SgfTree()

        @test parse_sgf("(;A[B])") == SgfTree(Dict("A" => ["B"]))

        @test parse_sgf("(;A[])") == SgfTree(Dict("A" => [""]))

        @test parse_sgf("(;A[b]C[d])") == SgfTree(Dict("A" => ["b"], "C" => ["d"]))

        @test parse_sgf("(;A[b][c][d])") == SgfTree(Dict("A" => ["b", "c", "d"]))

        @test parse_sgf("(;FF[4]C[root]SZ[19])") ==
              SgfTree(Dict("FF" => ["4"], "C" => ["root"], "SZ" => ["19"]))
    end

    @testset "Chained nodes and variations" begin
        @test parse_sgf("(;A[B];B[C])") ==
              SgfTree(Dict("A" => ["B"]), [SgfTree(Dict("B" => ["C"]))])

        @test parse_sgf("(;A[B](;B[C])(;C[D]))") == SgfTree(
            Dict("A" => ["B"]),
            [SgfTree(Dict("B" => ["C"])), SgfTree(Dict("C" => ["D"]))],
        )

        @test parse_sgf("(;FF[4](;B[aa];W[ab])(;B[dd];W[ee]))") == SgfTree(
            Dict("FF" => ["4"]),
            [
                SgfTree(Dict("B" => ["aa"]), [SgfTree(Dict("W" => ["ab"]))]),
                SgfTree(Dict("B" => ["dd"]), [SgfTree(Dict("W" => ["ee"]))]),
            ],
        )

        @test parse_sgf("(;A[1];B[2](;C[3])(;D[4];E[5]))") == SgfTree(
            Dict("A" => ["1"]),
            [
                SgfTree(
                    Dict("B" => ["2"]),
                    [
                        SgfTree(Dict("C" => ["3"])),
                        SgfTree(Dict("D" => ["4"]), [SgfTree(Dict("E" => ["5"]))]),
                    ],
                ),
            ],
        )
    end

    @testset "Escaping, whitespace, and UTF-8" begin
        # Escaped closing bracket, newlines preserved, tabs converted to spaces
        @test parse_sgf("(;A[\\]b\nc\nd\t\te \n\\]])") ==
              SgfTree(Dict("A" => ["]b\nc\nd  e \n]"]))

        # Escaped ordinary letters drop the leading backslash
        @test parse_sgf("(;A[\\a\\n\\t])") == SgfTree(Dict("A" => ["ant"]))

        # Escaped backslash before closing bracket
        @test parse_sgf("(;A[\\\\])") == SgfTree(Dict("A" => ["\\"]))

        # Soft line break (backslash + newline) is removed; plain newline is kept
        @test parse_sgf("(;A[hello\\\nworld\nnext])") ==
              SgfTree(Dict("A" => ["helloworld\nnext"]))

        # Tabs converted to spaces
        @test parse_sgf("(;A[a\tb\\\tc])") == SgfTree(Dict("A" => ["a b c"]))

        # Special characters including '@' and multi-byte UTF-8
        @test parse_sgf("(;C[user@host: 日本語 ☺])") ==
              SgfTree(Dict("C" => ["user@host: 日本語 ☺"]))

        # SubString input
        s = "prefix(;A[B])suffix"
        @test parse_sgf(SubString(s, 7, 13)) == SgfTree(Dict("A" => ["B"]))
    end
end
