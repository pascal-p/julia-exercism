using Test

include("./larg_pal_prod.jl")

@testset "largest palindrome prod / 1 digit number" begin
    @test lpp(1) == 9
    @test lpp₂(1) == (9, 9, 1) || (lpp₂(1)[1] == 9 && lpp₂(1)[2] * lpp₂(1)[3] == 9)
end

@testset "largest palindrome prod / 2 digit number" begin
    @test typeof(lpp(2)) <: Integer
    @test lpp(2) == 9009 # ≡ 99 × 91
    @test lpp(Int8(2)) == 9009
    @test lpp(UInt8(2)) == 9009
end

@testset "largest palindrome prod / 3 digit number" begin
    @test lpp(3) == 906609  # 993 × 913
end

@testset "largest palindrome prod / 4 digit number" begin
    @test lpp(4) == 99000099  # 9999 × 9901
end

@testset "largest palindrome prod / 5 digit number" begin
    @test lpp(5) == 9966006699  # ≡ 99979 × 99681
    @test lpp(Int32(5)) == 9966006699
end

@testset "largest palindrome prod / 6 digit number" begin
    @test lpp(6) == 999000000999
end

@testset "largest palindrome prod / 7 digit number" begin
    @test lpp(7) == 99956644665999 # ≡ 9998017 × 9997647
end

@testset "largest palindrome prod / 8 digit number" begin
    @test lpp(8) == 9999000000009999
end

@testset "largest palindrome prod / 9 digit number" begin
    @test lpp(9) == 999900665566009999
end

@testset "lpp₂ consolidated from runtests_alt" begin
    for (n, expected) ∈ [
        (2, 9009),
        (3, 906609),
        (4, 99000099),
        (5, 9966006699),
        (6, 999000000999),
        (7, 99956644665999),
        (8, 9999000000009999),
    ]
        pal, p, q = lpp₂(n)
        @test pal == expected
        @test p * q == pal
        @test 10^(n - 1) ≤ p ≤ 10^n - 1
        @test 10^(n - 1) ≤ q ≤ 10^n - 1
    end
    pal9, p9, q9 = lpp₂(9; f = 0.00099)
    @test pal9 == 999900665566009999
    @test p9 * q9 == pal9
end

@testset "ispalindrome edge cases" begin
    @test ispalindrome(0)
    @test ispalindrome(9)
    @test !ispalindrome(10)
    @test ispalindrome(9009)
    @test !ispalindrome(-121)
    @test ispalindrome(Int8(121))
    @test !ispalindrome(Int8(127))
    @test ispalindrome(UInt8(252))
    @test !ispalindrome(UInt8(255))
end

@testset "exceptions" begin
    @test_throws ArgumentError lpp(0)
    @test_throws ArgumentError lpp(-1)
    @test_throws ArgumentError lpp("aaa")
    @test_throws ArgumentError lpp(false)
    @test_throws ArgumentError lpp(true)
    @test_throws ArgumentError lpp₂(0)
    @test_throws ArgumentError lpp₂(-1)
    @test_throws ArgumentError lpp₂("aaa")
    @test_throws ArgumentError lpp₂(false)
    @test_throws ArgumentError lpp₂(true)
    @test_throws ArgumentError lpp₂(2; f = 0.0)
    @test_throws ArgumentError lpp₂(2; f = 1.5)
end
