using Test

include("grains.jl")

@testset "beginning squares" begin
    @test on_square(1) == 1
    @test on_square(2) == 2
    @test on_square(3) == 4
    @test on_square(4) == 8
    @test on_square(16) == 32768
    @test on_square(32) == 2147483648

    @test total_after(1) == 1
    @test total_after(3) == on_square(1) + on_square(2) + on_square(3)
end

@testset "ending squares" begin
    @test total_after(32) < total_after(64)

    N = 64
    @test on_square(N) == UInt64(2)^(N - 1)         # ==  9_223_372_036_854_775_808
    @test total_after(N) == UInt128(2)^N - 1        # == 18_446_744_073_709_551_615
    @test total_after(N) == typemax(UInt64)
end

@testset "Integer types" begin
    for T ∈ (Int8, Int16, Int32, Int64, Int128, UInt8, UInt16, UInt32, UInt64, BigInt)
        @test on_square(T(1)) == 1
        @test on_square(T(64)) == UInt128(1) << 63
        @test total_after(T(1)) == 1
        @test total_after(T(64)) == UInt128(2)^64 - 1
    end
end

@testset "Invalid values" begin
    @testset "DomainError carries offending value" begin
        for bad ∈
            (0, -1, -100, 65, typemax(Int), Int128(65), BigInt(0), BigInt(-1), BigInt(65))
            err = try
                on_square(bad)
            catch e
                e
            end
            @test err isa DomainError && err.val == bad

            err = try
                total_after(bad)
            catch e
                e
            end
            @test err isa DomainError && err.val == bad
        end
    end

    @testset "Bool rejected with ArgumentError" begin
        for b ∈ (false, true)
            @test_throws ArgumentError on_square(b)
            @test_throws ArgumentError total_after(b)
        end
    end
end
