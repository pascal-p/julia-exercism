using Test

include("resistor-color-trio.jl")

@testset "Orange and orange and black" begin
    @test label(["orange", "orange", "black"]) == "33 ohms"
end

@testset "Blue and grey and brown" begin
    @test label(["blue", "grey", "brown"]) == "680 ohms"
end

@testset "Red and black and red" begin
    @test label(["red", "black", "red"]) == "2 kiloohms"
end

@testset "Green and brown and orange" begin
    @test label(["green", "brown", "orange"]) == "51 kiloohms"
end

@testset "Yellow and violet and yellow" begin
    @test label(["yellow", "violet", "yellow"]) == "470 kiloohms"
end

@testset "Orange and orange and red" begin
    @test label(["orange", "orange", "red"]) == "3300 ohms"
end

@testset "All zero (minimum value)" begin
    @test label(["black", "black", "black"]) == "0 ohms"
    @test label(["black", "black", "white"]) == "0 ohms"
end

@testset "Unit and mega/giga prefixes" begin
    @test label(["black", "brown", "black"]) == "1 ohm"
    @test label(["blue", "violet", "blue"]) == "67 megaohms"
    @test label(["white", "white", "white"]) == "99 gigaohms"
end

@testset "All 10 color bands" begin
    @test label(["brown", "black", "black"]) == "10 ohms"
    @test label(["red", "orange", "black"]) == "23 ohms"
    @test label(["yellow", "green", "black"]) == "45 ohms"
    @test label(["blue", "violet", "black"]) == "67 ohms"
    @test label(["grey", "white", "black"]) == "89 ohms"
end

@testset "Extra bands ignored" begin
    @test label(["blue", "green", "yellow", "orange"]) == "650 kiloohms"
end

@testset "Case insensitivity and SubString vectors" begin
    @test label(["Orange", "ORANGE", "Black"]) == "33 ohms"
    @test label(split("orange-orange-black", '-')) == "33 ohms"
end

@testset "Invalid inputs" begin
    @test_throws ArgumentError label(["invalid", "black", "black"])
    @test_throws ArgumentError label(["black", "pink", "black"])
    @test_throws ArgumentError label(["orange", "orange"])
    @test_throws ArgumentError label(String[])
end
