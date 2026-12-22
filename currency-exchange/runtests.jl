using Test

include("exchange.jl")

@testset "Decimal" begin
    @test fieldtype(Decimal, :x) === Float64
    @test sprint(show, Decimal(106.25)) == "106.25"
    @test sprint(show, Decimal(100)) == "100"
    @test sprint(show, Decimal(7.5)) == "7.50"
end

@testset "exchange_money" begin
    input_data = [(100000, 0.84), (700000, 10.1), (127.5, 1.2), (0, 1.2)]
    output_data = [119047.62, 69306.93, 106.25, 0]

    for (input, expected) ∈ zip(input_data, output_data)
        @test exchange_money(input...) == Decimal(expected)
    end

    @test_throws ArgumentError exchange_money(100, 0)
    @test_throws ArgumentError exchange_money(100, -1.2)
    @test_throws ArgumentError exchange_money(-10, 1.2)
    @test_throws ArgumentError exchange_money(true, 1.2)
    @test_throws ArgumentError exchange_money(100, true)
    @test_throws ArgumentError exchange_money("100", 1.2)
end

@testset "get_change" begin
    input_data = [(463000, 5000), (1250, 120), (15000, 1380), (127.5, 120)]
    output_data = [458000, 1130, 13620, 7.5]

    for (input, expected) ∈ zip(input_data, output_data)
        @test get_change(input...) == Decimal(expected)
    end

    @test_throws ArgumentError get_change(100, 120)
    @test_throws ArgumentError get_change(-10, -20)
    @test_throws ArgumentError get_change(100, -5)
    @test_throws ArgumentError get_change(true, false)
    @test_throws ArgumentError get_change("100", 10)
end

@testset "get_value_of_bills" begin
    input_data = [(10000, 128), (50, 360), (200, 200), (5, 128), (0, 10), (5, 0)]
    output_data = [1280000, 18000, 40000, 640, 0, 0]

    for (input, expected) ∈ zip(input_data, output_data)
        @test get_value_of_bills(input...) == expected
    end

    @test get_value_of_bills(BigInt(5), BigInt(128)) == BigInt(640)
    @test_throws ArgumentError get_value_of_bills(-5, 10)
    @test_throws ArgumentError get_value_of_bills(5, -10)
    @test_throws ArgumentError get_value_of_bills(true, 5)
    @test_throws ArgumentError get_value_of_bills(5, false)
    @test_throws ArgumentError get_value_of_bills("5", 10)
end

@testset "get_number_of_bills" begin
    input_data = [(127.5, 5), (127.5, 20), (0, 5), (4.99, 5), (100, 10)]
    output_data = [25, 6, 0, 0, 10]

    for (input, expected) ∈ zip(input_data, output_data)
        @test get_number_of_bills(input...) == expected
    end

    @test_throws ArgumentError get_number_of_bills(100, 0)
    @test_throws ArgumentError get_number_of_bills(100, -5)
    @test_throws ArgumentError get_number_of_bills(-10, 5)
    @test_throws ArgumentError get_number_of_bills(true, 5)
    @test_throws ArgumentError get_number_of_bills(100, true)
    @test_throws ArgumentError get_number_of_bills("100", 5)
end

@testset "exchangeable_value" begin
    inputs = [
        (100000, 10.61, 10, 1),
        (1500, 0.84, 25, 40),
        (470000, 1050, 30, 10000000000),
        (470000, 0.00000009, 30, 700),
        (425.33, 0.0009, 30, 700),
        (127.25, 1.20, 10, 20),
        (127.25, 1.20, 10, 5),
        # Regression: must floor, not round, before dividing by denomination
        (99.8, 1.0, 0, 20),
        (99.7, 1.0, 0, 1),
    ]
    output_data = [8568, 1400, 0, 4017094016600, 363300, 80, 95, 80, 99]

    for (input, expected) ∈ zip(inputs, output_data)
        @test exchangeable_value(input...) == expected
    end

    @test_throws ArgumentError exchangeable_value(100, 0, 10, 5)
    @test_throws ArgumentError exchangeable_value(100, -1.2, 10, 5)
    @test_throws ArgumentError exchangeable_value(-10, 1.2, 10, 5)
    @test_throws ArgumentError exchangeable_value(100, 1.2, -10, 5)
    @test_throws ArgumentError exchangeable_value(100, 1.2, 10, 0)
    @test_throws ArgumentError exchangeable_value(100, 1.2, 10, -5)
    @test_throws ArgumentError exchangeable_value(true, 1.2, 10, 5)
    @test_throws ArgumentError exchangeable_value(100, 1.2, true, 5)
    @test_throws ArgumentError exchangeable_value(100, 1.2, 10, true)
    @test_throws ArgumentError exchangeable_value("100", 1.2, 10, 5)
end

@testset "non_exchangeable_value" begin
    inputs = [
        (100000, 10.61, 10, 1),
        (1500, 0.84, 25, 40),
        (470000, 1050, 30, 10000000000),
        (470000, 0.00000009, 30, 700),
        (425.33, 0.0009, 30, 700),
        (12000, 0.0096, 10, 50),
        (127.25, 1.20, 10, 20),
        (127.25, 1.20, 10, 5),
        # Regression: must floor, not round, so non-exchangeable is never negative
        (99.8, 1.0, 0, 20),
        (99.7, 1.0, 0, 1),
    ]
    output_data = [0, 28, 344, 494, 229, 13, 16, 1, 19, 0]

    for (input, expected) ∈ zip(inputs, output_data)
        @test non_exchangeable_value(input...) == expected
        b, r, s, d = input
        exc = exchangeable_value(input...)
        non_exc = non_exchangeable_value(input...)
        @test exc + non_exc == floor(Int, b / (r * (1 + s / 100)))
        @test 0 ≤ non_exc < d
    end

    @test_throws ArgumentError non_exchangeable_value(100, 0, 10, 5)
    @test_throws ArgumentError non_exchangeable_value(100, -1.2, 10, 5)
    @test_throws ArgumentError non_exchangeable_value(-10, 1.2, 10, 5)
    @test_throws ArgumentError non_exchangeable_value(100, 1.2, -10, 5)
    @test_throws ArgumentError non_exchangeable_value(100, 1.2, 10, 0)
    @test_throws ArgumentError non_exchangeable_value(100, 1.2, 10, -5)
    @test_throws ArgumentError non_exchangeable_value(true, 1.2, 10, 5)
    @test_throws ArgumentError non_exchangeable_value(100, 1.2, true, 5)
    @test_throws ArgumentError non_exchangeable_value(100, 1.2, 10, true)
    @test_throws ArgumentError non_exchangeable_value("100", 1.2, 10, 5)
end
