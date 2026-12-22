using Test

include("phone-number.jl")

# Julia 1.0 compat
if VERSION < v"1.1"
    @eval isnothing(::Any) = false
    @eval isnothing(::Nothing) = true
end

# Tests adapted from `problem-specifications//canonical-data.json` @ v1.2.0
# Returns the cleaned phone number as a digit string if given number is valid,
# else returns `nothing`.

const expected_number = "2234567890"

const valid_10digit_num = (
    "(223) 456-7890",
    "223.456.7890",
    "223 456   7890   ",
    "   223 456   7890   ",
    "223-456-7890",
)

const valid_11digit_num =
    ("12234567890", "  1 223 456 7890 ", "+1 (223) 456-7890", "   +1 ( 223) 456-7890")

const valid_digit_num =
    ("+1 (613)-995-0253", "613-995-0253", "1 613 995 0253", "613.995.0253")

const invalid_num = (
    "",
    "   ",
    "123456789",
    "1223456789",
    "22234567890",
    "321234567890",
    "122234567890",
    "123456789012",
    "223-abc-7890",
    "223-@:!-7890",
    "(023) 456-7890",
    "(123) 456-7890",
    "(223) 056-7890",
    "(223) 156-7890",
    "1 (023) 456-7890",
    "1 (123) 456-7890",
    "1 (223) 056-7890",
    "1 (223) 156-7890",
    "+(223) 456-7890",
    "+2234567890",
    "++1 223 456 7890",
    "+2 223 456 7890",
    "2 (223) 456-7890",
    "0 (223) 456-7890",
    "(223 456-7890",
    "223) 456-7890",
    "((223)) 456-7890",
    "223-(456)-7890",
    "223+456-7890",
    "1+2234567890",
    "٢23-456-7890",
    "223-456-789٢",
    "١2234567890",
)

@testset "clean 10-digit number" begin
    @testset "$number" for number in valid_10digit_num
        @test clean(number) == expected_number
    end
end

@testset "clean 11-digit number starting with 1" begin
    @testset "$number" for number in valid_11digit_num
        @test clean(number) == expected_number
    end
end

@testset "detect invalid number" begin
    @testset "$number" for number in invalid_num
        @test isnothing(clean(number))
    end
end

@testset "clean 10-digit or 11-digit number" begin
    @testset "$number" for number in valid_digit_num
        @test clean(number) == "6139950253"
    end
end

@testset "string types and whitespace" begin
    sub = SubString("call (223) 456-7890 now", 6, 19)
    @test clean(sub) == expected_number
    @test clean(Test.GenericString("(223) 456-7890")) == expected_number
    @test clean("\t 1-223-456-7890 \t") == expected_number
    @test clean("223-456-7890") isa String
end
