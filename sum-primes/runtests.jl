using Test

include("./sum_primes.jl")


@testset "basics" begin

    @test typeof(sum_primes(17)) <: Integer

    @test sum_primes(17) == 58 # sum([2, 3, 5, 7, 11, 13, 17])

    @test sum_primes(2001) == 277_050

    @test sum_primes(140_759) == 873_749_121

    @test sum_primes(2_000_000) == 142_913_828_922

end

@testset "boundaries and types" begin
    @test sum_primes(-10) == 0
    @test sum_primes(0) == 0
    @test sum_primes(1) == 0
    @test sum_primes(2) == 2
    @test sum_primes(3) == 5
    @test sum_primes(Int8(127)) == 1720
    @test sum_primes(UInt8(255)) == 6081
    @test sum_primes(Int32(2_000_000)) == 142_913_828_922
    @test sum_primes(big(17)) == big(58)
end

@testset "invalid arguments" begin
    @test_throws ArgumentError sum_primes("10")
    @test_throws ArgumentError sum_primes(17.5)
    @test_throws ArgumentError sum_primes(true)
    @test_throws ArgumentError sum_primes(false)
end
