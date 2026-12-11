using Test

include("high_scores.jl")

@testset "latest score" begin
    @test latest([100, 0, 90, 30]) == 30
    @test latest([40, 100, 70]) == 70
    @test latest([40]) == 40
    # @test latest([true, false]) == 0 # becaause boolean are true == 1, false == 0 / REJECT

    @test_throws Exception latest([-100, -90, -70])
    @test_throws Exception latest([100, 0, -90, 30])
    @test_throws Exception latest([10.0, π, ℯ])
    @test_throws Exception latest([])
    @test_throws Exception latest(40)
    @test_throws Exception latest([:foo, :bar])
    @test_throws Exception latest([true, false])
end

@testset "personal best" begin
    @test personal_best([40, 90, 70, 60, 50]) == 90
    @test personal_best([10, 30, 90, 30, 100, 20, 10, 0, 30, 40, 40, 70, 70]) == 100
    @test personal_best([100, 120, 150]) == 150
    @test personal_best([150, 120, 100]) == 150
    @test personal_best([120, 150, 100]) == 150

    @test_throws ArgumentError personal_best([])
    @test_throws ArgumentError personal_best(UInt[])
    @test_throws ArgumentError personal_best(Integer[])
    @test_throws ArgumentError personal_best([-10.0 -20.0 -100])
end

@testset "personal top 3" begin
    @test personal_top_3([10, 30, 90, 30, 100, 20, 10, 0, 30, 40, 40, 70, 70]) ==
          [100, 90, 70]
    @test personal_top_3([20, 10, 30]) == [30, 20, 10]
    @test personal_top_3([40, 20, 40, 30]) == [40, 40, 30]
    @test personal_top_3([30, 70]) == [70, 30]
    @test personal_top_3([40]) == [40]

    @test_throws ArgumentError personal_top_3([])
    @test_throws ArgumentError personal_top_3(UInt[])
end

@testset "Large integer types (Int128, BigInt) & non-mutation" begin
    @test latest(BigInt[10, 20, 30]) == 30
    @test personal_best(BigInt[10, 30, 20]) == 30
    @test personal_best([Int128(10)^30, Int128(1)]) == Int128(10)^30
    @test personal_top_3(BigInt[10, 30, 20, 40]) == [40, 30, 20]

    orig = [30, 10, 40, 20]
    top3 = personal_top_3(orig)
    @test top3 == [40, 30, 20]
    @test orig == [30, 10, 40, 20]
    @test top3 !== orig
end
