using Test

include("etl.jl")

@testset "no letter" begin
    input = Dict()
    output = Dict()

    @test transform(input) == output
end

@testset "a single letter" begin
    input = Dict(1=>['A'])
    output = Dict('a'=>1)

    @test transform(input) == output
end

@testset "single score with multiple letters" begin
    input = Dict(1=>['A', 'E', 'I', 'O', 'U'])
    output = Dict('a'=>1, 'e'=>1, 'i'=>1, 'o'=>1, 'u'=>1)

    @test transform(input) == output
end

@testset "multiple scores with multiple letters (or none) " begin
    input = Dict(1=>['A', 'E'], 2=>['D', 'G'], 20=>[])
    output = Dict('g'=>2, 'e'=>1, 'a'=>1, 'd'=>2)

    @test transform(input) == output
end


@testset "multiple scores with multiple letters" begin
    input = Dict(1=>['A', 'E'], 2=>['D', 'G'])
    output = Dict('g'=>2, 'e'=>1, 'a'=>1, 'd'=>2)

    @test transform(input) == output
end

@testset "multiple scores with differing numbers of letters" begin
    input = Dict(
        1=>['A', 'E', 'I', 'O', 'U', 'L', 'N', 'R', 'S', 'T'],
        2=>['D', 'G'],
        3=>['B', 'C', 'M', 'P'],
        4=>['F', 'H', 'V', 'W', 'Y'],
        5=>['K'],
        8=>['J', 'X'],
        10=>['Q', 'Z'],
    )

    output = Dict(
        'a'=>1,
        'b'=>3,
        'c'=>3,
        'd'=>2,
        'e'=>1,
        'f'=>4,
        'g'=>2,
        'h'=>4,
        'i'=>1,
        'j'=>8,
        'k'=>5,
        'l'=>1,
        'm'=>3,
        'n'=>1,
        'o'=>1,
        'p'=>3,
        'q'=>10,
        'r'=>1,
        's'=>1,
        't'=>1,
        'u'=>1,
        'v'=>4,
        'w'=>4,
        'x'=>8,
        'y'=>4,
        'z'=>10,
    )

    @test transform(input) == output
end

@testset "edge cases and type contracts" begin
    @testset "concrete return type on empty inputs" begin
        result = transform(Dict())
        @test isempty(result)
        @test result isa Dict{Char,Int}

        typed_empty = transform(Dict{Int,Vector{Char}}())
        @test isempty(typed_empty)
        @test typed_empty isa Dict{Char,Int}

        int32_empty = transform(Dict{Int32,Vector{Char}}())
        @test isempty(int32_empty)
        @test int32_empty isa Dict{Char,Int32}
    end

    @testset "non-Int integer scores" begin
        input = Dict(Int32(1) => ['A', 'E'], Int32(2) => ['D'])
        result = transform(input)
        @test result == Dict('a' => 1, 'e' => 1, 'd' => 2)
        @test result isa Dict{Char,Int32}
    end

    @testset "abstract score key type produces concrete Dict" begin
        input = Dict{Integer,Vector{Char}}(1 => ['A'], 2 => ['B'])
        result = transform(input)
        @test result == Dict('a' => 1, 'b' => 2)
        @test result isa Dict{Char,Int}
    end

    @testset "lowercase, mixed-case, and Unicode letters" begin
        input = Dict(1 => ['a', 'E', 'i'], 2 => ['É', 'Ā'], 4 => ['Ω'])
        result = transform(input)
        @test result == Dict('a' => 1, 'e' => 1, 'i' => 1, 'é' => 2, 'ā' => 2, 'ω' => 4)
        @test result isa Dict{Char,Int}
    end

    @testset "generic AbstractDict and iterable letter collections" begin
        imm = Base.ImmutableDict(1 => ('A', 'E'), 2 => ('D', 'G'))
        @test transform(imm) == Dict('a' => 1, 'e' => 1, 'd' => 2, 'g' => 2)
        @test transform(imm) isa Dict{Char,Int}

        str_letters = Dict(1 => "AE", 2 => "DG")
        @test transform(str_letters) == Dict('a' => 1, 'e' => 1, 'd' => 2, 'g' => 2)
        @test transform(str_letters) isa Dict{Char,Int}
    end
end
