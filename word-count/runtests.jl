using Test

include("word-count.jl")

@testset "no words" begin
    @test wordcount(" .\n,\t!^&*()~@#\$%{}[]:;'/<>") == Dict()
end

@testset "count one word" begin
    @test wordcount("word") == Dict("word" => 1)
end

@testset "count one of each word" begin
    @test wordcount("one of each") == Dict("one" => 1, "of" => 1, "each" => 1)
end

@testset "multiple occurrences of a word" begin
    @test wordcount("one fish two fish red fish blue fish") ==
          Dict("one" => 1, "fish" => 4, "two" => 1, "red" => 1, "blue" => 1)
end

@testset "handles cramped lists" begin
    @test wordcount("one,two,three") == Dict("one" => 1, "two" => 1, "three" => 1)
end

@testset "handles expanded lists" begin
    @test wordcount("one,\ntwo,\nthree") == Dict("one" => 1, "two" => 1, "three" => 1)
end

@testset "ignore punctuation" begin
    @test wordcount("car: carpet as java: javascript!!&@\$%^&") ==
          Dict("car" => 1, "carpet" => 1, "as" => 1, "java" => 1, "javascript" => 1)
end

@testset "include numbers" begin
    @test wordcount("testing, 1, 2 testing") == Dict("testing" => 2, "1" => 1, "2" => 1)
end

@testset "normalize case" begin
    @test wordcount("go Go GO Stop stop") == Dict("go" => 3, "stop" => 2)
end

@testset "with apostrophes" begin
    @test wordcount("First: don't laugh. Then: don't cry.") ==
          Dict("first" => 1, "don't" => 2, "laugh" => 1, "then" => 1, "cry" => 1)
end

@testset "with quotations" begin
    @test wordcount("Joe can't tell between 'large' and large.") == Dict(
        "joe" => 1,
        "can't" => 1,
        "tell" => 1,
        "between" => 1,
        "large" => 2,
        "and" => 1,
    )
end

@testset "with multi-quotations" begin
    @test wordcount("Cool, I'm on it Now, how about you? Cool \"101\" let's do it now!!") ==
          Dict(
        "now" => 2,
        "101" => 1,
        "it" => 2,
        "how" => 1,
        "about" => 1,
        "you" => 1,
        "i'm" => 1,
        "do" => 1,
        "cool" => 2,
        "on" => 1,
        "let's" => 1,
    )
end

@testset "non_alphanumeric" begin
    @test wordcount("hey,my_spacebar_is_broken") ==
          Dict("hey" => 1, "my" => 1, "spacebar" => 1, "is" => 1, "broken" => 1)
end

@testset "edge cases and types" begin
    @test wordcount("") == Dict{String,Int}()
    @test wordcount("") isa Dict{String,Int}
    @test wordcount(" .\n,\t!^&*()~@#\$%{}[]:;'/<>") isa Dict{String,Int}
    @test wordcount("''") == Dict{String,Int}()
    @test wordcount("' ' '''") == Dict{String,Int}()
    @test wordcount("'leading trailing'") == Dict("leading" => 1, "trailing" => 1)
    @test wordcount("('large') and \"'first: don't laugh'\"") ==
          Dict("large" => 1, "and" => 1, "first" => 1, "don't" => 1, "laugh" => 1)
    @test wordcount("one;two/three") == Dict("one" => 1, "two" => 1, "three" => 1)
    @test wordcount("well-known") == Dict("well" => 1, "known" => 1)
    @test wordcount("it''s") == Dict("it" => 1, "s" => 1)
    @test wordcount(SubString("  Hello, World!  ", 3, 15)) ==
          Dict("hello" => 1, "world" => 1)
    @test wordcount(SubString("foo foo", 1, 7)) isa Dict{String,Int}
    @test wordcount(
        "\"That's the password: 'PASSWORD 123'!\", cried the Special Agent.\nSo I fled.",
    ) == Dict(
        "that's" => 1,
        "the" => 2,
        "password" => 2,
        "123" => 1,
        "cried" => 1,
        "special" => 1,
        "agent" => 1,
        "so" => 1,
        "i" => 1,
        "fled" => 1,
    )
end
