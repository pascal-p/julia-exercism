using Test

include("./queen_attack.jl")

@testset "invalid position" begin
    # @test Queen{Int32}(Int32(2), Int32(2))
    @test_throws ArgumentError Queen{Int32}(Int32(0), Int32(-10))
    @test_throws ArgumentError Queen{Int32}(Int32(9), Int32(10))
    @test_throws ArgumentError Queen{Int32}(Int32(1), Int32(10))
end

@testset "cannot attack" begin
    T = Int32
    q = Queen{T}(T(2), T(2))

    @test !can_attack(q, Queen{T}(T(4), T(3)))
    @test !can_attack(q, Queen{T}(T(4), T(8)))
    @test !can_attack(q, Queen{T}(T(8), T(3)))
    @test !can_attack(q, Queen{T}(T(3), T(8)))

    @test_throws ArgumentError can_attack(q, Queen{T}(T(2), T(2))) # same pos.
end

@testset "can attack /1" begin
    T = Int32
    q = Queen{T}(T(2), T(2))

    @test can_attack(q, Queen{T}(T(8), T(8)))
    @test can_attack(q, Queen{T}(T(1), T(1)))
    @test can_attack(q, Queen{T}(T(1), T(3)))
    @test can_attack(q, Queen{T}(T(3), T(1)))

    @test can_attack(q, Queen{T}(T(3), T(2)))
    @test can_attack(q, Queen{T}(T(2), T(5)))
end

@testset "can attack /2" begin
    T = Int32
    q = Queen{T}(T(3), T(1))

    @test can_attack(q, Queen{T}(T(3), T(8)))
    @test can_attack(q, Queen{T}(T(3), T(2)))
    @test can_attack(q, Queen{T}(T(8), T(1)))
    @test can_attack(q, Queen{T}(T(1), T(1)))

    @test can_attack(q, Queen{T}(T(8), T(6)))
    @test can_attack(q, Queen{T}(T(5), T(3)))
    @test can_attack(q, Queen{T}(T(1), T(3)))
end

@testset "edge cases and integer subtypes" begin
    # Out-of-bounds boundaries on 1:8 board
    @test_throws ArgumentError Queen{Int32}(Int32(0), Int32(1))
    @test_throws ArgumentError Queen{Int32}(Int32(1), Int32(0))
    @test_throws ArgumentError Queen{Int32}(Int32(9), Int32(1))
    @test_throws ArgumentError Queen{Int32}(Int32(1), Int32(9))
    @test_throws ArgumentError Queen{Int32}(Int32(8), Int32(9))
    @test_throws ArgumentError Queen{Int32}(Int32(9), Int32(8))
    @test_throws ArgumentError Queen{Int32}(typemin(Int32), Int32(1))
    @test_throws ArgumentError Queen{Int32}(Int32(1), typemax(Int32))

    # Valid corners
    for r ∈ (1, 8), c ∈ (1, 8)
        @test get_pos(Queen(r, c)) == (r, c)
    end

    # Bool <: Integer rejection
    @test_throws ArgumentError Queen{Bool}(true, true)
    @test_throws ArgumentError Queen(true, false)
    @test_throws ArgumentError Queen(true, 2)
    @test_throws ArgumentError Queen(2, true)

    # Various Integer subtypes including Unsigned and BigInt
    for T ∈
        (Int8, UInt8, Int16, UInt16, Int32, UInt32, Int64, UInt64, Int128, UInt128, BigInt)
        q1 = Queen{T}(T(2), T(3))
        q2 = Queen{T}(T(5), T(6)) # main diagonal
        q_anti = Queen{T}(T(4), T(1)) # anti-diagonal: 2+3 == 4+1
        q_row = Queen{T}(T(2), T(8))
        q_col = Queen{T}(T(8), T(3))
        q_no = Queen{T}(T(4), T(4)) # knight-adjacent non-attacking

        @test get_pos(q1) == (T(2), T(3))
        @test can_attack(q1, q2)
        @test can_attack(q2, q1)
        @test can_attack(q1, q_anti)
        @test can_attack(q_anti, q1)
        @test can_attack(q1, q_row)
        @test can_attack(q1, q_col)
        @test !can_attack(q1, q_no)
        @test_throws ArgumentError can_attack(q1, Queen{T}(T(2), T(3)))
    end

    # Outer constructor and mixed Integer subtypes
    q_i32 = Queen(Int32(2), Int32(3))
    q_i64 = Queen(Int64(5), Int64(6))
    q_u8 = Queen(UInt8(4), UInt8(1))
    q_mix = Queen(Int32(2), UInt8(8))
    @test q_mix isa Queen
    @test get_pos(q_mix) == (2, 8)
    @test can_attack(q_i32, q_i64)
    @test can_attack(q_i32, q_u8)
    @test can_attack(q_u8, q_i32)
    @test can_attack(Queen(UInt8(2), UInt8(3)), q_i64)
    @test can_attack(q_i32, q_mix)
    @test_throws ArgumentError can_attack(
        Queen(Int32(2), Int32(3)),
        Queen(Int64(2), Int64(3)),
    )
end
