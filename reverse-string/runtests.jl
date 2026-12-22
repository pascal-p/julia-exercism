using Test

include("reverse-string.jl")

@testset "an empty string" begin
    @test myreverse("") == ""
    @test myreverse("") isa String
end

@testset "a single character" begin
    @test myreverse("a") == "a"
    @test myreverse("é") == "é"
    @test myreverse("λ") == "λ"
    @test myreverse("猫") == "猫"
end

@testset "a word" begin
    @test myreverse("robot") == "tobor"
end

@testset "a capitalized word" begin
    @test myreverse("Ramen") == "nemaR"
end

@testset "a sentence with punctuation" begin
    @test myreverse("I'm hungry!") == "!yrgnuh m'I"
end

@testset "a palindrome" begin
    @test myreverse("racecar") == "racecar"
end

@testset "an even-sized word" begin
    @test myreverse("drawer") == "reward"
end

@testset "reversing a string twice" begin
    @test myreverse(myreverse("gift")) == "gift"
end

@testset "multi-byte UTF-8" begin
    @test myreverse("café") == "éfac"
    @test myreverse("héllo") == "olléh"
    @test myreverse("日本語") == "語本日"
end

@testset "emoji" begin
    @test myreverse("hi 🐱") == "🐱 ih"
    @test myreverse("my 🚴 is in 🗾 😉") == "😉 🗾 ni si 🚴 ym"
end

@testset "AbstractString subtypes and concrete String return" begin
    sub = SubString("hello world", 1, 5)
    @test myreverse(sub) == "olleh"
    @test myreverse(sub) isa String

    gen = Test.GenericString("julia")
    @test myreverse(gen) == "ailuj"
    @test myreverse(gen) isa String
end

if @isdefined(TEST_GRAPHEMES) && TEST_GRAPHEMES
    @eval @testset "graphemes" begin
        @test myreverse("as⃝df̅") == "f̅ds⃝a"
        @test myreverse("hi 👋🏾") == "👋🏾 ih"
        @test myreverse("my 🚴 is in 🗾 😉") == "😉 🗾 ni si 🚴 ym"
        @test myreverse("e\u0301a") == "ae\u0301"
        @test myreverse("cafe\u0301") == "e\u0301fac"
        @test myreverse("👨\u200d👩\u200d👧\u200d👦a") == "a👨\u200d👩\u200d👧\u200d👦"
        @test myreverse("🇫🇷🇺🇸") == "🇺🇸🇫🇷"
        @test myreverse(myreverse("hi 👋🏾")) == "hi 👋🏾"
    end
end
