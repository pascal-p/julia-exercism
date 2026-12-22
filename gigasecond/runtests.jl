using Test
using Dates

include("gigasecond.jl")

samples = [
    DateTime("2011-04-25") => DateTime("2043-01-01T01:46:40"),
    DateTime("1977-06-13") => DateTime("2009-02-19T01:46:40"),
    DateTime("1959-07-19") => DateTime("1991-03-27T01:46:40"),
    DateTime("2015-01-24T22:00:00") => DateTime("2046-10-02T23:46:40"),
    DateTime("2015-01-24T23:59:59") => DateTime("2046-10-03T01:46:39"),
]

@testset "add gigasecond to $(input)" for (input, expected) ∈ samples
    @test add_gigasecond(input) == expected
end

@testset "edge cases" begin
    @testset "preserves milliseconds" begin
        @test add_gigasecond(DateTime(2000, 1, 1, 0, 0, 0, 500)) ==
              DateTime(2031, 9, 9, 1, 46, 40, 500)
        @test add_gigasecond(DateTime(1969, 12, 31, 23, 59, 59, 999)) ==
              DateTime(2001, 9, 9, 1, 46, 39, 999)
    end

    @testset "leap years (Feb 29)" begin
        @test add_gigasecond(DateTime(2000, 2, 29)) == DateTime(2031, 11, 7, 1, 46, 40)
        @test add_gigasecond(DateTime(2020, 2, 29, 12, 34, 56, 789)) ==
              DateTime(2051, 11, 7, 14, 21, 36, 789)
    end

    @testset "year-boundary crossing" begin
        @test add_gigasecond(DateTime(1999, 12, 31, 23, 59, 59)) ==
              DateTime(2031, 9, 9, 1, 46, 39)
    end

    @testset "pre-epoch and negative years" begin
        @test add_gigasecond(DateTime(0, 1, 1)) == DateTime(31, 9, 9, 1, 46, 40)
        @test add_gigasecond(DateTime(-100, 6, 15)) == DateTime(-68, 2, 22, 1, 46, 40)
    end

    @testset "Date input and exact return type" begin
        result = add_gigasecond(Date(2011, 4, 25))
        @test result isa DateTime
        @test result == DateTime("2043-01-01T01:46:40")
        @test add_gigasecond(DateTime(2011, 4, 25)) isa DateTime
    end

    @testset "exact 10^9 seconds (no float rounding)" begin
        d = DateTime(2011, 4, 25)
        @test add_gigasecond(d) - d == Millisecond(1_000_000_000_000)
    end
end
