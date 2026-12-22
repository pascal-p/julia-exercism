using Test

include("matrix.jl")

@testset "extract row from one number matrix" begin
    shape_ = (1,)
    matrix = YaMatrix{UInt32}(shape_; seed = 70)

    @test shape(matrix) == shape_
    @test row(matrix, 1) == UInt32[2947072849] # 0xafa8c351
end

@testset "can extract row" begin
    T = UInt32
    matrix = YaMatrix{T}("1 2\n3 4")

    @test row(matrix, 1) == T[1, 2]
end

@testset "extract row where numbers have ≠ widths" begin
    T = UInt16
    matrix = YaMatrix{T}("1 2\n10 20")

    @test row(matrix, 2) == T[10, 20]
end

@testset "can extract row from non square matrix with no corresponding column" begin
    T = UInt16
    matrix = YaMatrix{T}("1 2 3\n4 5 6\n7 8 9\n8 7 6")

    @test row(matrix, 4) == T[8, 7, 6]
end

@testset "extract column from one number matrix" begin
    T = UInt16
    matrix = YaMatrix{T}("1")

    @test column(matrix, 1) == T[1]
end

@testset "can extract column" begin
    T = UInt8
    matrix = YaMatrix{T}("1 2 3\n4 5 6\n7 8 9")

    @test column(matrix, 3) == T[3, 6, 9]
end

@testset "can extract column from non square matrix with no corresponding row" begin
    T = UInt32
    matrix = YaMatrix{T}("1 2 3 4\n5 6 7 8\n9 8 7 6")

    @test column(matrix, 4) == T[4, 8, 6]
end

@testset "extract column where numbers have ≠ widths" begin
    T = UInt32
    matrix = YaMatrix{T}("89 1903 3\n18 3 1\n9 4 800")

    @test column(matrix, 2) == T[1903, 3, 4]
end

@testset "negative and multi-digit integers with concrete Vector{Int}" begin
    matrix = YaMatrix{Int}("-12 345\n67 -8901\n0 42")

    @test shape(matrix) == (3, 2)
    r = row(matrix, 2)
    c = column(matrix, 1)
    @test r == [67, -8901]
    @test c == [-12, 67, 0]
    @test r isa Vector{Int}
    @test c isa Vector{Int}
end

@testset "trailing, leading, and multiple spaces and newlines" begin
    matrix = YaMatrix{Int}("  1   2\t3  \n\n 4  5   6 \r\n")

    @test shape(matrix) == (2, 3)
    @test row(matrix, 1) == [1, 2, 3]
    @test row(matrix, 2) == [4, 5, 6]
    @test column(matrix, 3) == [3, 6]
end

@testset "SubString input" begin
    raw = "header\n10 20 30\n40 50 60\nfooter"
    sub = SubString(raw, 8, 23)
    matrix = YaMatrix{Int}(sub)

    @test shape(matrix) == (2, 3)
    @test row(matrix, 1) == [10, 20, 30]
    @test column(matrix, 2) == [20, 50]
end

@testset "shape constructor without seed" begin
    matrix = YaMatrix{Int}((2, 3))
    @test shape(matrix) == (2, 3)
    @test row(matrix, 1) isa Vector{Int}
    @test length(row(matrix, 1)) == 3
    @test length(column(matrix, 1)) == 2
end

@testset "invalid inputs and out-of-bounds indices" begin
    @test_throws ArgumentError YaMatrix{Int}("")
    @test_throws ArgumentError YaMatrix{Int}("   \n  ")
    @test_throws DimensionMismatch YaMatrix{Int}("1 2 3\n4 5")
    @test_throws DimensionMismatch YaMatrix{Int}("1 2\n3 4 5")
    @test_throws ArgumentError YaMatrix{Int}(())
    @test_throws ArgumentError YaMatrix{Int}((1, 2, 3))
    @test_throws ArgumentError YaMatrix{Int}((0, 2))
    @test_throws ArgumentError YaMatrix{Int}((2, -1))

    matrix = YaMatrix{Int}("1 2\n3 4")
    @test_throws BoundsError row(matrix, 0)
    @test_throws BoundsError row(matrix, 3)
    @test_throws BoundsError column(matrix, 0)
    @test_throws BoundsError column(matrix, 3)
end
