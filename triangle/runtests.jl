using Test

include("triangle.jl")

@testset "check equilateral triangles" begin
    @testset "true if all sides are equal" begin
        @test is_equilateral([2, 2, 2])
        @test is_equilateral([0.5, 0.5, 0.5])
    end

    @testset "false if any side is unequal" begin
        @test !is_equilateral([2, 3, 2])
    end

    @testset "false if no sides are equal" begin
        @test !is_equilateral([5, 4, 6])
    end

    @testset "false if invalid triangle" begin
        @test !is_equilateral([0, 0, 0])
    end
end

@testset "check isosceles triangles" begin
    @testset "true if at least 2 sides are equal" begin
        @test is_isosceles([3, 4, 4])
        @test is_isosceles([4, 3, 4])
        @test is_isosceles([4, 4, 3])
        @test is_isosceles([4, 4, 4])

        @test is_isosceles([0.4, 0.5, 0.5])
        @test is_isosceles([0.5, 0.4, 0.5])
        @test is_isosceles([0.5, 0.5, 0.4])
    end

    @testset "false if no sides are equal" begin
        @test !is_isosceles([2, 3, 4])
    end

    @testset "false if invalid triangle" begin
        @test !is_isosceles([1, 1, 3])
    end
end


@testset "check scalene triangles" begin
    @testset "true if no sides are equal" begin
        @test is_scalene([5, 4, 6]) == true
        @test is_scalene([0.5, 0.4, 0.6]) == true
    end

    @testset "false if at least 2 sides are equal" begin
        @test !is_scalene([3, 4, 4])
        @test !is_scalene([4, 3, 4])
        @test !is_scalene([4, 4, 3])
        @test !is_scalene([4, 4, 4])
        @test !is_scalene([0.4, 0.5, 0.5])
        @test !is_scalene([0.5, 0.4, 0.5])
        @test !is_scalene([0.5, 0.5, 0.4])
    end

    @testset "false if invalid triangle" begin
        @test !is_scalene([7, 3, 2])
    end
end

@testset "edge cases" begin
    @testset "zero and negative sides" begin
        @test !is_equilateral([0, 0, 0])
        @test !is_equilateral([-1, -1, -1])
        @test !is_isosceles([0, 0, 0])
        @test !is_isosceles([0, 2, 2])
        @test !is_isosceles([-1, 2, 2])
        @test !is_isosceles([-1, -1, -1])
        @test !is_scalene([0, 1, 2])
        @test !is_scalene([-1, 2, 3])
        @test !is_scalene([0, 2, 3])
    end

    @testset "degenerate triangles (a + b == c)" begin
        @test is_isosceles([1, 1, 2])
        @test is_isosceles([2, 1, 1])
        @test is_scalene([1, 2, 3])
        @test is_scalene([3, 1, 2])
    end

    @testset "overflow safety" begin
        M = typemax(Int)
        @test is_equilateral([M, M, M])
        @test is_isosceles([M, M, M])
        @test is_isosceles([M, M, 1])
        @test is_scalene([M, M - 1, M - 2])
        @test !is_isosceles([1, 1, M])
        @test !is_scalene([1, 2, M])
    end

    @testset "NaN and Inf" begin
        @test !is_equilateral([NaN, NaN, NaN])
        @test !is_isosceles([NaN, NaN, 1.0])
        @test !is_scalene([NaN, 2.0, 3.0])
        @test !is_equilateral([Inf, Inf, Inf])
        @test !is_isosceles([Inf, Inf, 1.0])
        @test !is_scalene([Inf, 2.0, 3.0])
        @test !is_isosceles([-Inf, 2.0, 2.0])
    end

    @testset "Rationals, mixed Real, tuples, and views" begin
        @test is_equilateral([1 // 2, 1 // 2, 1 // 2])
        @test is_isosceles([1 // 2, 1 // 3, 1 // 2])
        @test is_scalene([1 // 2, 1 // 3, 1 // 4])
        @test is_equilateral(Real[2, 2.0, 2//1])
        @test is_isosceles(Real[3, 4.0, 4])
        @test is_scalene(Real[3, 4.0, 5//1])
        @test is_equilateral((2, 2, 2))
        @test is_isosceles((3, 4, 4))
        @test is_scalene((5, 4, 6))
        @test is_isosceles((3, 4.0, 4))
        v = [10, 3, 4, 4, 20]
        @test is_isosceles(@view v[2:4])
    end

    @testset "invalid argument shapes and Bool" begin
        @test_throws ArgumentError is_equilateral([1, 2])
        @test_throws ArgumentError is_isosceles([1, 2, 3, 4])
        @test_throws ArgumentError is_scalene(Int[])
        @test_throws ArgumentError is_equilateral((1, 2))
        @test_throws ArgumentError is_isosceles((1, 2, 3, 4))
        @test_throws ArgumentError is_equilateral([true, true, true])
        @test_throws ArgumentError is_isosceles([true, false, true])
        @test_throws ArgumentError is_scalene((true, true, false))
        @test_throws ArgumentError is_equilateral(Real[true, 1, 1])
    end
end
