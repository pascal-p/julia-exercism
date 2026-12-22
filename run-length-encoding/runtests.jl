using Test

include("run-length-encoding.jl")


# Tests adapted from `problem-specifications//canonical-data.json` @ v1.0.0
# Encode and decode the strings under the given specifications.

@testset "encode strings" begin
    @test encode("") == ""
    @test encode("A") == "A"
    @test encode(" ") == " "
    @test encode("XYZ") == "XYZ"
    @test encode("AABBBCCCC") == "2A3B4C"
    @test encode("WWWWWWWWWWWWBWWWWWWWWWWWWBBBWWWWWWWWWWWWWWWWWWWWWWWWB") == "12WB12W3B24WB"
    @test encode("aabbbcccc") == "2a3b4c"
    @test encode("  hsqq qww  ") == "2 hs2q q2w2 "
    @test encode("aaaAAAaaaaAAAA ") == "3a3A4a4A "
    @test encode("          ") == "10 "
    @test encode("A"^100) == "100A"
    @test encode(SubString("  AABBB  ", 3, 7)) == "2A3B"
    @test encode(SubString("  AABBB  ", 3, 7)) isa String
    @test encode("") isa String
end

@testset "decode strings" begin
    @test decode("") == ""
    @test decode("A") == "A"
    @test decode(" ") == " "
    @test decode("XYZ") == "XYZ"
    @test decode("2A3B4C") == "AABBBCCCC"
    @test decode("12WB12W3B24WB") == "WWWWWWWWWWWWBWWWWWWWWWWWWBBBWWWWWWWWWWWWWWWWWWWWWWWWB"
    @test decode("2a3b4c") == "aabbbcccc"
    @test decode("2 hs2q q2w2 ") == "  hsqq qww  "
    @test decode("10 ") == "          "
    @test decode("100A") == "A"^100
    @test decode(SubString("  2A3B  ", 3, 6)) == "AABBB"
    @test decode(SubString("  2A3B  ", 3, 6)) isa String
    @test decode("") isa String
end

@testset "encode then decode" begin
    @test decode(encode("")) == ""
    @test decode(encode("A")) == "A"
    @test decode(encode("zzz ZZ  zZ")) == "zzz ZZ  zZ"
    @test decode(encode("Ooooops Salut le Monde")) == "Ooooops Salut le Monde"
    long_msg = "A"^100 * "   " * "z"^42 * "b"
    @test decode(encode(long_msg)) == long_msg
end

@testset "error handling" begin
    @test_throws ArgumentError encode("XY@Z")
    @test_throws ArgumentError encode("XY Z1234aaa")
    @test_throws ArgumentError encode("a\tb")
    @test_throws ArgumentError encode("a\nb")
    @test_throws ArgumentError encode("é")
    @test_throws ArgumentError encode("éa")
    @test_throws ArgumentError encode("aé")
    @test_throws ArgumentError encode("αβ")
    @test_throws ArgumentError encode("K")
    @test_throws ArgumentError decode("XY@Z")
    @test_throws ArgumentError decode("XYZ2")
    @test_throws ArgumentError decode("abc3")
    @test_throws ArgumentError decode("2")
    @test_throws ArgumentError decode("123")
    @test_throws ArgumentError decode("2@")
    @test_throws ArgumentError decode("2\t")
    @test_throws ArgumentError decode("2é")
    @test_throws ArgumentError decode("α")
    @test_throws ArgumentError decode("K")
    @test_throws OverflowError decode("999999999999999999999A")
end
