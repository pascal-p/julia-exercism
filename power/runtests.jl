using Test

include("power.jl")
for (fn_name, power_fn) ∈ [
    ("std_power", std_power),
    ("fast_rec_power", fast_power_rec),
    ("fast_power", fast_power),
]
    @testset "basics $(fn_name)" begin
        @test power_fn(2, 0)[1] == 1
        @test power_fn(2, 1)[1] == 2
        @test power_fn(1, 2)[1] == 1
        @test power_fn(1, 10)[1] == 1

        @test power_fn(1, 10_000_000)[1] == 1
        @test power_fn(0, 10_000_000)[1] == 0
        @test power_fn(0, 1)[1] == 0
        @test power_fn(0, 2)[1] == 0
        @test power_fn(-1, 0)[1] == 1
        @test power_fn(-1, 1)[1] == -1
        @test power_fn(-1, 2)[1] == 1
        @test power_fn(-1, 3)[1] == -1
        @test power_fn(3, 2)[1] == 9
        @test power_fn(16, 2)[1] == 256

        @test power_fn(5, 3)[1] == 125
        @test power_fn(-5, 3)[1] == -125

        @test power_fn(6, 3)[1] == 216
        @test power_fn(-6, 3)[1] == -216

        @test power_fn(-7, 6)[1] == 117649
    end

    @testset "correctness $(fn_name)" begin
        @test power_fn(2, 11)[1] == 2048
        @test power_fn(-2, 11)[1] == -2048
        @test power_fn(3, 13)[1] == 1_594_323
        @test power_fn(2, 20)[1] == 1_048_576
        @test power_fn(6, 20)[1] == 3656158440062976

        @test power_fn(UInt128(2), 64)[1] == 18446744073709551616
        @test power_fn(BigInt(2), 128)[1] == 340282366920938463463374607431768211456
    end

    @testset "operation count and type stability $(fn_name)" begin
        @test power_fn(3, 2) == (9, 1)
        @test power_fn(BigInt(2), 0)[1] isa BigInt
        @test power_fn(BigInt(0), 5)[1] isa BigInt
        @test power_fn(BigInt(1), 5)[1] isa BigInt
    end

    @testset "Exceptions $(fn_name)" begin
        @test_throws ArgumentError power_fn(2, -3)
        @test_throws ArgumentError power_fn(0, 0)
        @test_throws ArgumentError power_fn(true, 3)
        @test_throws ArgumentError power_fn(2, false)
    end
end

@testset "fast exponentiation counts" begin
    @test fast_power(2, 11) == (2048, 5)
    @test fast_power_rec(2, 11) == (2048, 5)
    @test fast_power(BigInt(2), 128)[2] == 7
    @test fast_power_rec(BigInt(2), 128)[2] == 7
    @test fast_power(1, BigInt(10)^30) == (1, 0)
    @test fast_power_rec(1, BigInt(10)^30) == (1, 0)
    @test fast_power(-1, BigInt(10)^30 + 1) == (-1, 5) ||
          fast_power(-1, BigInt(10)^30 + 1)[1] == -1
    @test fast_power_rec(-1, BigInt(10)^30 + 1)[1] == -1
end
