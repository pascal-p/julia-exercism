using Test

include("robot-simulator.jl")

@testset "constructor" begin
    r = Robot((0, 0), NORTH)
    @test position(r) == Point(0, 0)
    @test heading(r) == NORTH

    r = Robot((-1, -1), SOUTH)
    @test position(r) == Point{Int}(-1, -1)
    @test heading(r) == SOUTH
end

@testset "mutating functions should return robot" begin
    r = Robot((0, 0), NORTH)
    @test r == turn_right!(r)
    @test r == turn_left!(r)
    @test r == advance!(r)
    @test r == move!(r, "A")
end

@testset "rotate +π/2" begin
    r = Robot((0, 0), NORTH)

    turn_right!(r)
    @test position(r) == Point(0, 0)
    @test heading(r) == EAST

    turn_right!(r)
    @test heading(r) == SOUTH

    turn_right!(r)
    @test heading(r) == WEST

    turn_right!(r)
    @test heading(r) == NORTH
end

@testset "rotate -π/2" begin
    r = Robot((0, 0), NORTH)

    turn_left!(r)
    @test position(r) == Point(0, 0)
    @test heading(r) == WEST

    turn_left!(r)
    @test heading(r) == SOUTH

    turn_left!(r)
    @test heading(r) == EAST

    turn_left!(r)
    @test heading(r) == NORTH
end

@testset "advance" begin
    r = Robot((0, 0), NORTH)
    advance!(r)

    @test heading(r) == NORTH
    @test position(r) == Point(0, 1)

    @test position(advance!(Robot((0, 0), SOUTH))) == Point(0, -1)
    @test position(advance!(Robot((0, 0), EAST))) == Point(1, 0)
    @test position(advance!(Robot((0, 0), WEST))) == Point(-1, 0)
end

@testset "instructions" begin
    @testset "moving east and north from README" begin
        r = Robot((7, 3), NORTH)
        move!(r, "RAALAL")

        @test position(r) == Point(9, 4)
        @test heading(r) == WEST
    end

    @testset "move west and north" begin
        r = Robot((0, 0), NORTH)
        move!(r, "LAAARALA")

        @test position(r) == Point(-4, 1)
        @test heading(r) == WEST
    end

    @testset "move west and south" begin
        r = Robot((2, -7), EAST)
        move!(r, "RRAAAAALA")

        @test position(r) == Point(-3, -8)
        @test heading(r) == SOUTH
    end

    @testset "move east and north" begin
        r = Robot((8, 4), SOUTH)
        move!(r, "LAAARRRALLLL")

        @test position(r) == Point(11, 5)
        @test heading(r) == NORTH
    end

    @testset "exception incorrect instructions" begin
        r = Robot((8, 4), SOUTH)
        @test_throws ArgumentError move!(r, "LAMB")
        # Strong exception guarantee: failed move! must not partially mutate r
        @test position(r) == Point(8, 4)
        @test heading(r) == SOUTH
    end
end

@testset "edge cases and Base contracts" begin
    # Immutability / no aliasing on position(r)
    r = Robot((0, 0), NORTH)
    p0 = position(r)
    advance!(r)
    @test p0 == Point(0, 0)
    @test position(r) == Point(0, 1)

    # Mutating functions return the exact same Robot instance
    @test turn_right!(r) === r
    @test turn_left!(r) === r
    @test advance!(r) === r
    @test move!(r, "") === r

    # Point equality, hash, iszero, and mixed integer types
    @test Point(Int32(1), Int32(2)) == Point(1, 2)
    @test hash(Point(Int32(1), Int32(2))) == hash(Point(1, 2))
    @test length(Set([Point(1, 2), Point(1, 2), Point(Int32(1), Int32(2))])) == 1
    @test iszero(Point(0, 0))
    @test !iszero(Point(0, 1))
    @test Point(Int32(3), 4) === Point(3, 4)

    # Robot with Point constructor, mixed tuple, and non-Int integer types
    r32 = Robot((Int32(0), Int32(0)), EAST)
    advance!(r32)
    @test position(r32) === Point(Int32(1), Int32(0))
    @test position(Robot(Point(5, -2), WEST)) == Point(5, -2)
    @test position(Robot((Int32(1), 2), NORTH)) === Point(1, 2)

    # Empty, lowercase, and SubString instructions
    r_sub = Robot((7, 3), NORTH)
    move!(r_sub, "")
    @test position(r_sub) == Point(7, 3)
    @test heading(r_sub) == NORTH
    move!(r_sub, SubString("xxraalalxx", 3, 8))
    @test position(r_sub) == Point(9, 4)
    @test heading(r_sub) == WEST

    # Bool <: Integer coordinates must be rejected cleanly
    @test_throws ArgumentError Point(false, false)
    @test_throws ArgumentError Point(true, 0)
    @test_throws ArgumentError Point(0, false)
    @test_throws ArgumentError Point{Bool}(false, false)
    @test_throws ArgumentError Point{Int}(true, 0)
    @test_throws ArgumentError Robot((false, false), NORTH)
    @test_throws ArgumentError Robot((true, 0), NORTH)
end
