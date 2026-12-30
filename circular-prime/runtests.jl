using Test

include("./circular_prime.jl")

function _trial_primes(n::Integer)
    primes = Int[]
    for k ∈ 2:n
        is_p = true
        for d ∈ 2:isqrt(k)
            if k % d == 0
                is_p = false
                break
            end
        end
        is_p && push!(primes, k)
    end
    primes
end

function gen_prime(n)
    Sieve{Int}([FIRST_PRIME..., collect(23:2:n)...], fill(true, length(FIRST_PRIME)), n)
end

@testset "correctness" begin
    @test circular_prime(100) isa Integer
    @test circular_prime(100) == 13
    @test circular_prime(200) == 17     # includes 197 (rot 971) and 199 (rot 991)
    @test circular_prime(500) == 20
    @test circular_prime(1000) == 25
    @test circular_prime(2000) == 27
    @test circular_prime(100_000) == 43
    @test circular_prime(250_000) == 45
    @test circular_prime(500_000) == 49
    @test circular_prime(750_000) == 49
    @test circular_prime(1_000_000) == 55
end

@testset "edge cases" begin
    @test circular_prime(-5) == 0
    @test circular_prime(0) == 0
    @test circular_prime(1) == 0
    @test circular_prime(2) == 1
    @test circular_prime(11) == 5       # 2, 3, 5, 7, 11
    @test rotation(1000) == [1000, 1, 10, 100]
    @test rotation(197) == [197, 971, 719]
    @test rotation(11) == [11]
    @test eltype(rotation(197)) === Int
end

@testset "sieve correctness (consolidated from runtests_gen_prime.jl)" begin
    for (n, np, lastp) ∈ [
        (100, 25, 97),
        (200, 46, 199),
        (500, 95, 499),
        (1_000, 168, 997),
        (2_000, 303, 1999),
        (5_000, 669, 4999),
        (10_000, 1229, 9973),
    ]
        s = gen_prime(n)
        @test s.np == np
        @test s.lastp == lastp
        @test collect(s) == _trial_primes(n)
    end

    # Passing a full-length flag vector must not throw UndefVarError
    s_small = Sieve{Int}([2, 3, 5, 7], fill(true, 4), 7)
    @test s_small.np == 4
    @test s_small.lastp == 7
    @test collect(s_small) == [2, 3, 5, 7]

    s100 = gen_prime(100)
    @test is_prime(s100, 2)
    @test is_prime(s100, 97)
    @test !is_prime(s100, 1)
    @test !is_prime(s100, 100)
end
