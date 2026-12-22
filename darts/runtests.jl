using Test

include("darts.jl")

@testset "Missed target" begin
    @test score(-9, 9) == 0
end

@testset "On the outer circle" begin
    @test score(0, 10) == 1
end

@testset "On the middle circle" begin
    @test score(-5, 0) == 5
end

@testset "On the inner circle" begin
    @test score(0, -1) == 10
end

@testset "Exactly on centre" begin
    @test score(0, 0) == 10
end

@testset "Near the centre" begin
    @test score(-0.1, -0.1) == 10
end

@testset "Just within the inner circle" begin
    @test score(0.7, 0.7) == 10
end

@testset "Just outside the inner circle" begin
    @test score(0.8, -0.8) == 5
end

@testset "Just within the middle circle" begin
    @test score(-3.5, 3.5) == 5
end

@testset "Just outside the middle circle" begin
    @test score(-3.6, -3.6) == 1
end

@testset "Just within the outer circle" begin
    @test score(-7.0, 7.0) == 1
end

@testset "Just outside the outer circle" begin
    @test score(7.1, -7.1) == 0
end

@testset "Asymmetric position between the inner and middle circles" begin
    @test score(0.5, -4) == 5
end

@testset "Exceptions" begin
    @test_throws DomainError score('5', '4')

    @test_throws DomainError score(".5", "-4.2")

    @test_throws DomainError score("bar", "foo")

    @test_throws DomainError score(1 + 2im, 0)

    @test_throws ArgumentError score(true, false)
    @test_throws ArgumentError score(true, 0)
    @test_throws ArgumentError score(0, false)
end

@testset "Exact ring boundaries and Pythagorean triples" begin
    @test score(1, 0) == 10
    @test score(-1, 0) == 10
    @test score(0, 1) == 10
    @test score(3, 4) == 5
    @test score(-3, -4) == 5
    @test score(5, 0) == 5
    @test score(0, -5) == 5
    @test score(6, 8) == 1
    @test score(-8, 6) == 1
    @test score(10, 0) == 1
    @test score(-10, 0) == 1
    @test score(0, -10) == 1
end

@testset "Overflow, NaN, and Inf" begin
    @test score(10^10, 0) == 0
    @test score(typemax(Int64), 0) == 0
    @test score(typemin(Int64), 0) == 0
    @test score(1e200, 0.0) == 0
    @test score(Inf, 0) == 0
    @test score(0, -Inf) == 0
    @test score(NaN, 0) == 0
    @test score(0, NaN) == 0
    @test score(NaN, NaN) == 0
end

@testset "Mixed Real types" begin
    @test score(0, 1.0) == 10
    @test score(3, 4.0) == 5
    @test score(3 // 5, 4 // 5) == 10
    @test score(3 // 5, 4.0) == 5
    @test score(big(10)^30, 0) == 0
    @test score(Float32(0.5), Float64(0.5)) == 10
end
