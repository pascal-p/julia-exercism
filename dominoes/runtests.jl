using Test

include("dominoes.jl")

function is_valid_chain(input, chain)
    isnothing(chain) && return false
    length(chain) == length(input) || return false
    isempty(input) && return isempty(chain)
    chain[end][2] == chain[1][1] || return false
    for ix ∈ 1:(length(chain)-1)
        chain[ix][2] == chain[ix+1][1] || return false
    end
    sort([minmax(a, b) for (a, b) ∈ chain]) == sort([minmax(a, b) for (a, b) ∈ input])
end

@testset "dominoes" begin
    @testset "empty input" begin
        @test can_chain([]) == []
        @test can_chain(Tuple{UInt8,UInt8}[]) == Tuple{UInt8,UInt8}[]
        @test can_chain(Tuple{UInt8,UInt8}[]) isa Vector{Tuple{UInt8,UInt8}}
        @test can_chain(Tuple{Int,Int}[]) == Tuple{Int,Int}[]
        @test can_chain(Tuple{Int,Int}[]) isa Vector{Tuple{Int,Int}}
    end

    @testset "singleton" begin
        s = [(TT(1), TT(1))]
        res = can_chain(s)
        @test res == [(TT(1), TT(1))]
        @test res !== s # must not alias input
    end

    @testset "singleton that cannot be chained" begin
        @test isnothing(can_chain([(TT(1), TT(2))]))
    end

    @testset "2 element list" begin
        input = [(TT(1), TT(2)), (TT(1), TT(2))]
        @test is_valid_chain(input, can_chain(input))
    end

    @testset "2 element list that cannot be chained" begin
        @test isnothing(can_chain([(TT(1), TT(2)), (TT(1), TT(3))]))
    end

    @testset "3 element list" begin
        input = [(TT(1), TT(2)), (TT(3), TT(1)), (TT(2), TT(3))]
        @test is_valid_chain(input, can_chain(input))
    end

    @testset "can reverse" begin
        input = [(TT(1), TT(2)), (TT(1), TT(3)), (TT(2), TT(3))]
        @test is_valid_chain(input, can_chain(input))
    end

    @testset "3 element list that cannot be chained" begin
        @test isnothing(can_chain([(TT(1), TT(2)), (TT(4), TT(1)), (TT(2), TT(3))]))
    end

    @testset "disconnected single isolated" begin
        @test isnothing(
            can_chain([(TT(1), TT(2)), (TT(2), TT(3)), (TT(3), TT(1)), (TT(4), TT(4))]),
        )
    end

    @testset "disconnected two loops" begin
        @test isnothing(
            can_chain([(TT(1), TT(2)), (TT(2), TT(1)), (TT(3), TT(4)), (TT(4), TT(3))]),
        )
        @test isnothing(can_chain([(TT(1), TT(1)), (TT(2), TT(2))]))
        @test isnothing(can_chain([(1, 2), (2, 3), (3, 1), (4, 5), (5, 6), (6, 4)]))
    end

    @testset "need backtrack (including reversed orientations)" begin
        input1 =
            [(TT(1), TT(2)), (TT(2), TT(3)), (TT(3), TT(1)), (TT(2), TT(4)), (TT(2), TT(4))]
        @test is_valid_chain(input1, can_chain(input1))

        # Reversed (4, 2) stones previously failed when unreversed (2, 3) existed
        input2 =
            [(TT(1), TT(2)), (TT(2), TT(3)), (TT(3), TT(1)), (TT(4), TT(2)), (TT(4), TT(2))]
        @test is_valid_chain(input2, can_chain(input2))

        input3 = [(1, 2), (2, 1), (3, 2), (4, 3), (4, 2)]
        @test is_valid_chain(input3, can_chain(input3))
    end

    @testset "separate loops" begin
        input = [
            (TT(1), TT(2)),
            (TT(2), TT(3)),
            (TT(3), TT(1)),
            (TT(1), TT(1)),
            (TT(2), TT(2)),
            (TT(3), TT(3)),
        ]
        @test is_valid_chain(input, can_chain(input))
    end

    @testset "9 elements" begin
        input = [
            (TT(1), TT(2)),
            (TT(5), TT(3)),
            (TT(3), TT(1)),
            (TT(1), TT(2)),
            (TT(2), TT(4)),
            (TT(1), TT(6)),
            (TT(2), TT(3)),
            (TT(3), TT(4)),
            (TT(5), TT(6)),
        ]
        @test is_valid_chain(input, can_chain(input))
    end

    @testset "edge cases, duplicates, zero pips, and large chains" begin
        # Zero pips
        zero_input = [(0, 1), (1, 2), (2, 0)]
        @test is_valid_chain(zero_input, can_chain(zero_input))

        # Multiple identical self-loops
        loops = [(1, 1), (1, 1), (1, 1)]
        @test is_valid_chain(loops, can_chain(loops))

        # Duplicate parallel stones
        dups = [(1, 2), (1, 2), (2, 3), (2, 3), (3, 1), (3, 1)]
        @test is_valid_chain(dups, can_chain(dups))

        # Input must not be mutated
        orig = [(1, 2), (3, 1), (2, 3)]
        saved = copy(orig)
        @test is_valid_chain(orig, can_chain(orig))
        @test orig == saved

        # >255 stones (previously overflowed UInt8 count)
        big_u8 = repeat([(0x01, 0x02)], 300)
        @test is_valid_chain(big_u8, can_chain(big_u8))

        big_cycle = [(ix, mod1(ix + 1, 300)) for ix ∈ 1:300]
        @test is_valid_chain(big_cycle, can_chain(big_cycle))
    end

    @testset "generic integer types and Bool rejection" begin
        for T ∈ (Int8, UInt8, Int32, Int64, BigInt)
            input = [(T(1), T(2)), (T(3), T(1)), (T(2), T(3))]
            res = can_chain(input)
            @test is_valid_chain(input, res)
            @test res isa Vector{Tuple{T,T}}
        end

        # Mixed tuple element types promote cleanly
        mixed = [(Int8(1), Int16(2)), (Int8(3), Int16(1)), (Int8(2), Int16(3))]
        res_mixed = can_chain(mixed)
        @test is_valid_chain(mixed, res_mixed)
        @test res_mixed isa Vector{Tuple{Int16,Int16}}

        # SubArray view and Vector{Any} with valid tuples
        arr = [(1, 2), (2, 3), (3, 1), (9, 9)]
        @test is_valid_chain(arr[1:3], can_chain(@view arr[1:3]))
        @test is_valid_chain([(1, 2), (2, 1)], can_chain(Any[(1, 2), (2, 1)]))

        # Bool <: Integer rejected
        @test_throws ArgumentError can_chain([(true, true)])
        @test_throws ArgumentError can_chain([(true, false), (false, true)])
        @test_throws ArgumentError can_chain(Any[(true, true)])
    end
end
