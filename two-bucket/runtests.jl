using Test

include("./two_bucket.jl")

@testset "b1(3L) and b2(5L) make 1L / :one" begin
    @test measure(3, 5, 1, :one) == (4, :one, 5)
end

@testset "b1(5L) and b2(3L) make 4L" begin
    @test measure(5, 3, 4, :one) == (6, :one, 3)
    @test measure(5, 3, 4, :two) == (8, :one, 0)
end

@testset "goal larger than both buckets is impossible" begin
    @test_throws ArgumentError measure(5, 3, 7, :one)
    @test_throws ArgumentError measure(5, 3, 7, :two)
    @test_throws ArgumentError measure(6, 15, 18, :one)
    @test_throws ArgumentError measure(6, 15, 18, :two)
    @test_throws ArgumentError measure(2, 15, 17, :one)
    @test_throws ArgumentError measure(2, 15, 17, :two)
    @test_throws ArgumentError measure(5, 7, 8, :one)
end

@testset "b1(3L) and b2(5L) make 1L / :two" begin
    @test measure(3, 5, 1, :two) == (8, :two, 3)
end

@testset "b1(7L) and b2(11L) make 2L / :one" begin
    @test measure(7, 11, 2, :one) == (14, :one, 11)
end

@testset "b1(7L) and b2(11L) make 2L / :two" begin
    @test measure(7, 11, 2, :two) == (18, :two, 7)
end

@testset "b1(1L) and b2(3L) make 3L / :two" begin
    @test measure(1, 3, 3, :two) == (1, :two, 0)
end

@testset "b1(1L) and b2(3L) make 2L / :two" begin
    @test measure(1, 3, 2, :two) == (2, :two, 1)
end

@testset "goal equals other bucket capacity (2-move shortcut)" begin
    @test measure(2, 3, 3, :one) == (2, :two, 2)
    @test measure(1, 3, 3, :one) == (2, :two, 1)
    @test measure(3, 2, 3, :two) == (2, :one, 2)
    @test measure(3, 5, 3, :one) == (1, :one, 0)
end

@testset "b1(6L) and b2(15L) impossible goals" begin
    @test_throws ArgumentError measure(6, 15, 2, :one)
    @test_throws ArgumentError measure(6, 15, 5, :one)
    @test_throws ArgumentError measure(6, 15, 4, :two)
end

@testset "b1(6L) and b2(15L) make 9L" begin
    @test measure(6, 15, 9, :one) == (10, :two, 0)
    @test measure(6, 15, 9, :two) == (2, :two, 6)
end

@testset "b1(2L) and b2(15L) make 1L" begin
    @test measure(2, 15, 1, :one) == (16, :one, 15)
    @test measure(2, 15, 1, :two) == (14, :two, 2)
end

@testset "equal bucket capacities" begin
    @test measure(3, 3, 3, :one) == (1, :one, 0)
    @test measure(3, 3, 3, :two) == (1, :two, 0)
    @test_throws ArgumentError measure(3, 3, 1, :one)
    @test_throws ArgumentError measure(3, 3, 2, :two)
end

@testset "invalid arguments throw ArgumentError" begin
    # Non-positive capacities
    @test_throws ArgumentError measure(0, 5, 1, :one)
    @test_throws ArgumentError measure(3, 0, 1, :one)
    @test_throws ArgumentError measure(-3, 5, 1, :one)
    @test_throws ArgumentError measure(3, -5, 1, :one)

    # Non-positive goal
    @test_throws ArgumentError measure(3, 5, 0, :one)
    @test_throws ArgumentError measure(3, 5, -1, :one)

    # Invalid starting bucket symbol
    @test_throws ArgumentError measure(3, 5, 1, :three)
    @test_throws ArgumentError measure(3, 5, 1, :both)

    # Bool <: Integer rejection
    @test_throws ArgumentError measure(true, 5, 1, :one)
    @test_throws ArgumentError measure(3, true, 1, :one)
    @test_throws ArgumentError measure(3, 5, true, :one)
    @test_throws ArgumentError measure(true, true, true, :one)
end

@testset "integer subtypes and narrow-type move counts" begin
    for T ∈
        (Int8, UInt8, Int16, UInt16, Int32, UInt32, Int64, UInt64, Int128, UInt128, BigInt)
        @test measure(T(3), T(5), T(1), :one) == (4, :one, T(5))
        @test measure(T(2), T(3), T(3), :one) == (2, :two, T(2))
        @test measure(T(1), T(3), T(3), :two) == (1, :two, T(0))
    end

    # Mixed integer types
    @test measure(Int32(3), UInt8(5), Int64(1), :one) == (4, :one, 5)
    @test measure(UInt8(7), Int16(11), Int32(2), :two) == (18, :two, 7)

    # Move count exceeding typemax(Int8) (127) must not overflow
    @test measure(Int8(100), Int8(99), Int8(1), :one) == (2, :one, Int8(99))
    @test measure(Int8(100), Int8(99), Int8(1), :two) == (392, :two, Int8(100))
    @test measure(UInt8(100), UInt8(99), UInt8(1), :two) == (392, :two, UInt8(100))
end
