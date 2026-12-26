using Test

include("./food_chain.jl")

@testset "first paragraph - fly" begin
    @test recite(1, 1) == String[
        "I know an old lady who swallowed a fly.",
        "I don't know why she swallowed the fly. Perhaps she'll die.",
    ]
end

@testset "2nd paragraph - spider/fly" begin
    @test recite(2, 2) == String[
        "I know an old lady who swallowed a spider.",
        "It wriggled and jiggled and tickled inside her.",
        "She swallowed the spider to catch the fly.",
        "I don't know why she swallowed the fly. Perhaps she'll die.",
    ]
end

@testset "3rd paragraph - bird/spider/fly" begin
    @test recite(3, 3) == String[
        "I know an old lady who swallowed a bird.",
        "How absurd to swallow a bird!",
        "She swallowed the bird to catch the spider that wriggled and jiggled and tickled inside her.",
        "She swallowed the spider to catch the fly.",
        "I don't know why she swallowed the fly. Perhaps she'll die.",
    ]
end

@testset "4th paragraph - cat/bird/spider/fly" begin
    @test recite(4, 4) == String[
        "I know an old lady who swallowed a cat.",
        "Imagine that, to swallow a cat!",
        "She swallowed the cat to catch the bird.",
        "She swallowed the bird to catch the spider that wriggled and jiggled and tickled inside her.",
        "She swallowed the spider to catch the fly.",
        "I don't know why she swallowed the fly. Perhaps she'll die.",
    ]
end

@testset "5th paragraph - dog/cat/bird/spider/fly" begin
    @test recite(5, 5) == String[
        "I know an old lady who swallowed a dog.",
        "What a hog, to swallow a dog!",
        "She swallowed the dog to catch the cat.",
        "She swallowed the cat to catch the bird.",
        "She swallowed the bird to catch the spider that wriggled and jiggled and tickled inside her.",
        "She swallowed the spider to catch the fly.",
        "I don't know why she swallowed the fly. Perhaps she'll die.",
    ]
end

@testset "6th paragraph - goat/dog/cat/bird/spider/fly" begin
    @test recite(6, 6) == String[
        "I know an old lady who swallowed a goat.",
        "Just opened her throat and swallowed a goat!",
        "She swallowed the goat to catch the dog.",
        "She swallowed the dog to catch the cat.",
        "She swallowed the cat to catch the bird.",
        "She swallowed the bird to catch the spider that wriggled and jiggled and tickled inside her.",
        "She swallowed the spider to catch the fly.",
        "I don't know why she swallowed the fly. Perhaps she'll die.",
    ]
end

@testset "7th paragraph - cow/goat/dog/cat/bird/spider/fly" begin
    @test recite(7, 7) == String[
        "I know an old lady who swallowed a cow.",
        "I don't know how she swallowed a cow!",
        "She swallowed the cow to catch the goat.",
        "She swallowed the goat to catch the dog.",
        "She swallowed the dog to catch the cat.",
        "She swallowed the cat to catch the bird.",
        "She swallowed the bird to catch the spider that wriggled and jiggled and tickled inside her.",
        "She swallowed the spider to catch the fly.",
        "I don't know why she swallowed the fly. Perhaps she'll die.",
    ]
end

@testset "8th paragraph - horse/ dead" begin
    @test recite(8, 8) ==
          ["I know an old lady who swallowed a horse.", "She's dead, of course!"]
end

@testset "multiple verses 1-3" begin
    @test recite(1, 3) == String[
        "I know an old lady who swallowed a fly.",
        "I don't know why she swallowed the fly. Perhaps she'll die.",
        "",
        "I know an old lady who swallowed a spider.",
        "It wriggled and jiggled and tickled inside her.",
        "She swallowed the spider to catch the fly.",
        "I don't know why she swallowed the fly. Perhaps she'll die.",
        "",
        "I know an old lady who swallowed a bird.",
        "How absurd to swallow a bird!",
        "She swallowed the bird to catch the spider that wriggled and jiggled and tickled inside her.",
        "She swallowed the spider to catch the fly.",
        "I don't know why she swallowed the fly. Perhaps she'll die.",
    ]
end

@testset "multiple verses 1-8" begin
    @test recite(1, 8) == String[
        "I know an old lady who swallowed a fly.",
        "I don't know why she swallowed the fly. Perhaps she'll die.",
        "",
        "I know an old lady who swallowed a spider.",
        "It wriggled and jiggled and tickled inside her.",
        "She swallowed the spider to catch the fly.",
        "I don't know why she swallowed the fly. Perhaps she'll die.",
        "",
        "I know an old lady who swallowed a bird.",
        "How absurd to swallow a bird!",
        "She swallowed the bird to catch the spider that wriggled and jiggled and tickled inside her.",
        "She swallowed the spider to catch the fly.",
        "I don't know why she swallowed the fly. Perhaps she'll die.",
        "",
        "I know an old lady who swallowed a cat.",
        "Imagine that, to swallow a cat!",
        "She swallowed the cat to catch the bird.",
        "She swallowed the bird to catch the spider that wriggled and jiggled and tickled inside her.",
        "She swallowed the spider to catch the fly.",
        "I don't know why she swallowed the fly. Perhaps she'll die.",
        "",
        "I know an old lady who swallowed a dog.",
        "What a hog, to swallow a dog!",
        "She swallowed the dog to catch the cat.",
        "She swallowed the cat to catch the bird.",
        "She swallowed the bird to catch the spider that wriggled and jiggled and tickled inside her.",
        "She swallowed the spider to catch the fly.",
        "I don't know why she swallowed the fly. Perhaps she'll die.",
        "",
        "I know an old lady who swallowed a goat.",
        "Just opened her throat and swallowed a goat!",
        "She swallowed the goat to catch the dog.",
        "She swallowed the dog to catch the cat.",
        "She swallowed the cat to catch the bird.",
        "She swallowed the bird to catch the spider that wriggled and jiggled and tickled inside her.",
        "She swallowed the spider to catch the fly.",
        "I don't know why she swallowed the fly. Perhaps she'll die.",
        "",
        "I know an old lady who swallowed a cow.",
        "I don't know how she swallowed a cow!",
        "She swallowed the cow to catch the goat.",
        "She swallowed the goat to catch the dog.",
        "She swallowed the dog to catch the cat.",
        "She swallowed the cat to catch the bird.",
        "She swallowed the bird to catch the spider that wriggled and jiggled and tickled inside her.",
        "She swallowed the spider to catch the fly.",
        "I don't know why she swallowed the fly. Perhaps she'll die.",
        "",
        "I know an old lady who swallowed a horse.",
        "She's dead, of course!",
    ]
end

@testset "additional verse ranges" begin
    @test recite(2, 4) == vcat(recite(2, 2), [""], recite(3, 3), [""], recite(4, 4))
    @test recite(7, 8) == vcat(recite(7, 7), [""], recite(8, 8))
    for v ∈ 1:8
        res = recite(v, v)
        @test res isa Vector{String}
        @test res == strophe(v)
    end
end

@testset "validation and boundary errors" begin
    @test_throws ArgumentError recite(0, 1)
    @test_throws ArgumentError recite(-1, 2)
    @test_throws ArgumentError recite(1, 9)
    @test_throws ArgumentError recite(9, 9)
    @test_throws ArgumentError recite(0, 0)
    @test_throws ArgumentError recite(1, 0)
    @test_throws ArgumentError recite(5, 3)
    @test_throws ArgumentError recite(8, 1)
    @test_throws ArgumentError recite(typemin(Int), 1)
    @test_throws ArgumentError recite(1, typemax(Int))
    @test_throws ArgumentError strophe(0)
    @test_throws ArgumentError strophe(9)
    @test_throws ArgumentError strophe(-2)
end

@testset "generic integer types and Bool rejection" begin
    expected_1_3 = recite(1, 3)
    for T ∈ (Int8, UInt8, Int16, UInt16, Int32, UInt32, Int64, UInt64, Int128, BigInt)
        @test recite(T(1), T(3)) == expected_1_3
        @test strophe(T(8)) == recite(8, 8)
    end
    @test recite(Int8(1), UInt8(3)) == expected_1_3

    @test_throws ArgumentError recite(true, true)
    @test_throws ArgumentError recite(false, true)
    @test_throws ArgumentError recite(1, true)
    @test_throws ArgumentError recite(true, 3)
    @test_throws ArgumentError strophe(true)
    @test_throws ArgumentError strophe(false)
end
