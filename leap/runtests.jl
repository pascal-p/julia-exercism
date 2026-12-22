using Test

include("leap.jl")

@testset "Year not divisible by 4: common year" begin
    @test !is_leap_year(2015)
end

@testset "Year divisible by 4, not divisible by 100: leap year" begin
    @test is_leap_year(2016)
end

@testset "Year divisible by 100, not divisible by 400: common year" begin
    @test !is_leap_year(2100)
end

@testset "Year divisible by 400: leap year" begin
    @test is_leap_year(2000)
end

@testset "Year divisible by 4: leap year" begin
    @test is_leap_year(1996)
end

@testset "Additional Gregorian calendar rules" begin
    @test !is_leap_year(1970)
    @test is_leap_year(1960)
    @test !is_leap_year(1900)
    @test !is_leap_year(1800)
    @test is_leap_year(2400)
    @test !is_leap_year(1997)
end

@testset "Year zero and negative years (proleptic Gregorian)" begin
    @test is_leap_year(0)
    @test !is_leap_year(-1)
    @test is_leap_year(-4)
    @test !is_leap_year(-100)
    @test is_leap_year(-400)
end

@testset "Integer types and boundaries" begin
    @test is_leap_year(Int16(2000))
    @test !is_leap_year(Int16(1900))
    @test is_leap_year(UInt(2000))
    @test !is_leap_year(UInt(2100))
    @test is_leap_year(BigInt(2000))
    @test !is_leap_year(BigInt(2100))
    @test is_leap_year(BigInt(10)^100)
    @test !is_leap_year(typemax(Int))
    @test is_leap_year(typemax(Int) - 3)
end

@testset "Invalid inputs" begin
    @test_throws ArgumentError is_leap_year(true)
    @test_throws ArgumentError is_leap_year(false)
    @test_throws MethodError is_leap_year(2000.0)
end
