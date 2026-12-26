using Test

import Random

include("robot-name.jl")

# Random names means a risk of collisions.
const history = Set{String}()

isname(x) = occursin(r"^[A-Z]{2}[0-9]{3}$", x)

@time @testset "one robot" begin
    global r1 = Robot()
    push!(history, name(r1))

    @testset "name of robot is valid" begin
        @test isname(name(r1))
    end

    @testset "names of robot instance are valid and unique in history" begin
        # @testset sets the same seed every time for reproducibility, but we're
        # undoing that deliberately with Random.seed!() to increase the chance
        # of seeing collisions.
        Random.seed!()
        for _ ∈ 1:1000
            reset!(r1)

            @test isname(name(r1))
            @test !in(name(r1), history)

            push!(history, name(r1))
        end
    end
end

@time @testset "two robots" begin
    global r2 = Robot()
    global r3 = Robot()

    @testset "names of robots are valid" begin
        @test isname(name(r2))
        @test isname(name(r3))
    end

    @testset "names of robots are not equal" begin
        @test name(r2) != name(r3)
    end

    @testset "names of both robots are unique in history" begin
        @test !in(name(r2), history)
        @test !in(name(r3), history)
    end

    push!(history, name(r2))
    push!(history, name(r3))
end

@time @testset "many robots" begin
    Random.seed!()
    robots = Robot[]

    for i = 1:50_000  # also tried 100_000 and 1_000_000
        push!(robots, Robot())

        @testset "name of robot is valid and unique in history" begin
            @test isname(name(robots[i]))
            @test !in(name(robots[i]), history)
        end

        push!(history, name(robots[i]))
    end

    @testset "fresh names of reset robots are valid and unique in history" begin
        Random.seed!()
        for r in robots
            reset!(r)
            @test isname(name(r))
            @test !in(name(r), history)
            push!(history, name(r))
        end
    end
end

@testset "edge cases, laziness, and pool exhaustion" begin
    # Name persists across repeated calls without reset!
    r = Robot()
    first_name = name(r)
    @test isname(first_name)
    @test name(r) == first_name
    @test first_name ∉ history
    push!(history, first_name)

    # reset! mutates and returns the same instance, and wipes the name lazily
    @test reset!(r) === r
    rem_before = NAME_POOL.remaining
    reset!(r)
    reset!(r)
    @test NAME_POOL.remaining == rem_before
    second_name = name(r)
    @test isname(second_name)
    @test second_name ≠ first_name
    @test second_name ∉ history
    push!(history, second_name)

    # Unique names even when RNG is repeatedly reseeded identically
    seeded_names = Set{String}()
    for _ ∈ 1:50
        Random.seed!(42)
        rb = Robot()
        n = name(rb)
        @test isname(n)
        @test n ∉ seeded_names
        @test n ∉ history
        push!(seeded_names, n)
        push!(history, n)
    end

    # Boundary formatting and full pool exhaustion without collisions
    @test _format_name(0) == "AA000"
    @test _format_name(MAX_NAMES - 1) == "ZZ999"

    small_pool = NamePool(500)
    drawn = Set{String}()
    for _ ∈ 1:500
        n = _next_name!(small_pool)
        @test isname(n)
        push!(drawn, n)
    end
    @test length(drawn) == 500
    @test isempty(small_pool.swaps)
    @test_throws ErrorException _next_name!(small_pool)
end
