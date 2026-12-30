using Test

include("arcade_game.jl")

@testset "Task 1" begin
    @test eat_ghost(true, true) ≡ true
    @test eat_ghost(false, true) ≡ false
    @test eat_ghost(true, false) ≡ false
    @test eat_ghost(false, false) ≡ false
end

@testset "Task 2" begin
    @test score(false, true) ≡ true
    @test score(true, false) ≡ true
    @test score(false, false) ≡ false
    @test score(true, true) ≡ true
end

@testset "Task 3" begin
    @test lose(true, false) ≡ false
    @test lose(true, true) ≡ false
    @test lose(false, true) ≡ true
    @test lose(false, false) ≡ false
end

@testset "Task 4" begin
    @test win(true, false, false) ≡ true
    @test win(true, false, true) ≡ false
    @test win(true, true, false) ≡ true
    @test win(true, true, true) ≡ true
    @test win(false, false, false) ≡ false
    @test win(false, false, true) ≡ false
    @test win(false, true, false) ≡ false
    @test win(false, true, true) ≡ false
end

@testset "Non-Bool inputs rejected" begin
    @test_throws MethodError eat_ghost(1, true)
    @test_throws MethodError eat_ghost(true, 0)
    @test_throws MethodError score(1, false)
    @test_throws MethodError score(false, nothing)
    @test_throws MethodError lose(0, true)
    @test_throws MethodError lose(false, "true")
    @test_throws MethodError win(1, false, false)
    @test_throws MethodError win(true, 0, false)
    @test_throws MethodError win(true, false, nothing)
end
