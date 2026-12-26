using Test

include("change.jl")

@testset "Change..." begin
    @test find_fewest_coins([1, 5, 10, 25, 100], 1) == [1]
    @test find_fewest_coins([1, 5, 10, 25, 100], 15) == [5, 10]
    @test find_fewest_coins([1, 5, 10, 25, 100], 25) == [25]
    @test find_fewest_coins([1, 5, 10, 25, 100], 55) == [5, 25, 25]

    @test find_fewest_coins([1, 4, 15, 20, 50], 23) == [4, 4, 15]
    @test find_fewest_coins([1, 5, 10, 21, 25], 63) == [21, 21, 21]

    @test find_fewest_coins([1, 2, 5, 10, 20, 50, 100], 999) ==
          [2, 2, 5, 20, 20, 50, 100, 100, 100, 100, 100, 100, 100, 100, 100]
    @test find_fewest_coins([1, 2, 5, 10, 20, 50, 100, 500], 1999) ==
          [2, 2, 5, 20, 20, 50, 100, 100, 100, 100, 500, 500, 500]
    @test find_fewest_coins([1, 2, 5, 10, 20, 50, 100, 500], 10999) ==
          [2, 2, 5, 20, 20, 50, 100, 100, 100, 100, [500 for _ = 1:21]...]
    @test find_fewest_coins([1, 2, 5, 10, 20, 50, 100, 500], 20999) ==
          [2, 2, 5, 20, 20, 50, 100, 100, 100, 100, [500 for _ = 1:41]...]

    @test find_fewest_coins([1, 5, 10, 21, 25], 0) == []
    @test find_fewest_coins([2, 5, 10, 20, 50], 21) == [2, 2, 2, 5, 10]
    @test find_fewest_coins([4, 5], 27) == [4, 4, 4, 5, 5, 5]
end

@testset "Change - exceptions" begin
    @test_throws ArgumentError find_fewest_coins([1, 2, 5], -5)  # target < 0
    @test_throws ArgumentError find_fewest_coins([5, 10], 94)    # target not reachable
    @test_throws ArgumentError find_fewest_coins([5, 10], 3)     # target smaller than smallest coin
    @test_throws ArgumentError find_fewest_coins(Int[], 5)       # empty coins, positive target
    @test_throws ArgumentError find_fewest_coins([0, 1, 5], 5)   # zero-valued coin
    @test_throws ArgumentError find_fewest_coins([-1, 5], 10)    # negative-valued coin
    @test_throws ArgumentError find_fewest_coins([0, 1, 5], 0)   # invalid coin even for target == 0
    @test_throws ArgumentError find_fewest_coins([-5, 1], 0)     # negative coin even for target == 0
    @test_throws ArgumentError find_fewest_coins(UInt[1, 5], -5) # negative target with unsigned coins
    @test_throws ArgumentError find_fewest_coins([true], 1)      # Bool coins rejected
    @test_throws ArgumentError find_fewest_coins([1, 5], true)   # Bool target rejected
    @test_throws ArgumentError find_fewest_coins([true], false)  # Bool coins and target rejected
end

@testset "Change - edge cases and generic types" begin
    @test find_fewest_coins([1, 10, 11], 20) == [10, 10]
    @test find_fewest_coins(Int[], 0) == Int[]
    @test find_fewest_coins([1, 5], 0) isa Vector{Int}

    # Unsorted and duplicate coins return sorted output without mutating input
    unsorted = [10, 5, 1]
    @test find_fewest_coins(unsorted, 15) == [5, 10]
    @test unsorted == [10, 5, 1]
    @test find_fewest_coins([25, 21, 10, 5, 1], 63) == [21, 21, 21]
    @test find_fewest_coins([5, 1, 5, 10, 10], 15) == [5, 10]

    # Generic integer types, boundaries, and AbstractVector views/ranges
    res32 = find_fewest_coins(Int32[1, 5, 10], Int32(15))
    @test res32 == Int32[5, 10] && res32 isa Vector{Int32}
    @test find_fewest_coins(Int32[1, 5], Int32(0)) isa Vector{Int32}
    @test find_fewest_coins(Int32[1, 5, 10], 15) == [5, 10]
    @test find_fewest_coins(Int8[1, 5, 10], Int8(127)) ==
          vcat(fill(Int8(1), 2), Int8(5), fill(Int8(10), 12))
    @test find_fewest_coins(UInt8[1, 5, 10], UInt8(15)) == UInt8[5, 10]
    @test find_fewest_coins(UInt64[1, 5, typemax(UInt64)], UInt64(10)) == UInt64[5, 5]
    @test find_fewest_coins(1:5, 9) == [4, 5]
    @test find_fewest_coins(@view([1, 5, 10, 25][1:3]), 15) == [5, 10]
end
