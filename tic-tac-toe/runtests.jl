using Test

include("tic_tac_toe.jl")

@testset "Game construction and validation" begin
    g = Game()
    @test g.n == 3
    @test num_empty_cells(g) == 9
    @test has_empty_cells(g)
    @test available_moves(g) == collect(0:8)

    g4 = Game(4)
    @test g4.n == 4
    @test num_empty_cells(g4) == 16

    @test_throws ArgumentError Game(2)
    @test_throws ArgumentError Game(0)
    @test_throws ArgumentError Game(-3)
end

@testset "Moves, resets, and bounds" begin
    g = Game(3)
    @test move!(g, 0, :X)
    @test num_empty_cells(g) == 8
    @test 0 ∉ available_moves(g)
    @test_throws ArgumentError move!(g, 0, :O)
    @test_throws ArgumentError move!(g, -1, :X)
    @test_throws ArgumentError move!(g, 9, :X)

    reset!(g, 0)
    @test num_empty_cells(g) == 9
    @test 0 ∈ available_moves(g)
    @test_throws ArgumentError reset!(g, -1)
    @test_throws ArgumentError reset!(g, 9)
end

@testset "Win detection" begin
    @testset "row win" begin
        g = Game(3)
        move!(g, 3, :X)
        move!(g, 4, :X)
        @test isnothing(g.current_winner[1])
        move!(g, 5, :X)
        @test g.current_winner[1] == :X
    end

    @testset "column win" begin
        g = Game(3)
        move!(g, 1, :O)
        move!(g, 4, :O)
        @test isnothing(g.current_winner[1])
        move!(g, 7, :O)
        @test g.current_winner[1] == :O
    end

    @testset "main diagonal win" begin
        g = Game(3)
        move!(g, 0, :X)
        move!(g, 4, :X)
        @test isnothing(g.current_winner[1])
        move!(g, 8, :X)
        @test g.current_winner[1] == :X
    end

    @testset "anti-diagonal win" begin
        g = Game(3)
        move!(g, 2, :O)
        move!(g, 4, :O)
        @test isnothing(g.current_winner[1])
        move!(g, 6, :O)
        @test g.current_winner[1] == :O
    end

    @testset "4x4 diagonal win" begin
        g = Game(4)
        for cell ∈ (3, 6, 9)
            move!(g, cell, :X)
            @test isnothing(g.current_winner[1])
        end
        move!(g, 12, :X)
        @test g.current_winner[1] == :X
    end
end

@testset "Player validation" begin
    @test_throws ArgumentError HPlayer(:Z)
    @test_throws ArgumentError RPlayer(:Z)
    @test_throws ArgumentError CPlayer(:Z)
    @test RPlayer(:X) == RPlayer(:X)
    @test RPlayer(:X) ≠ RPlayer(:O)
    @test HPlayer(:X) ≠ RPlayer(:X)

    g = Game(3)
    @test get_move(HPlayer(:X), g; io = IOBuffer("bad\n99\n4\n")) == 4
    @test_throws ArgumentError play(Game(3), RPlayer(:O), RPlayer(:X); disp_game = false)
    @test_throws ArgumentError play(Game(3), RPlayer(:X), RPlayer(:X); disp_game = false)
end

@testset "CPlayer minimax correctness" begin
    @testset "takes immediate win with 3 empty cells left" begin
        # Board:
        # O O _
        # X X _
        # X O _
        # O must play 2 to win immediately (not play randomly when 3 cells remain)
        g = Game(3)
        move!(g, 0, :O)
        move!(g, 1, :O)
        move!(g, 3, :X)
        move!(g, 4, :X)
        move!(g, 6, :X)
        move!(g, 7, :O)
        cp = CPlayer(:O)
        for _ ∈ 1:20
            @test get_move(cp, g) == 2
        end
    end

    @testset "blocks opponent immediate win with 3 empty cells left" begin
        # Board:
        # X X _
        # O O X
        # _ O _
        # O has no immediate win; must block X at cell 2
        g = Game(3)
        move!(g, 0, :X)
        move!(g, 1, :X)
        move!(g, 3, :O)
        move!(g, 4, :O)
        move!(g, 5, :X)
        move!(g, 7, :O)
        cp = CPlayer(:O)
        for _ ∈ 1:20
            @test get_move(cp, g) == 2
        end
    end

    @testset "CPlayer vs CPlayer always ties" begin
        g = Game(3)
        @test isnothing(play(g, CPlayer(:X), CPlayer(:O); disp_game = false))
    end

    @testset "CPlayer never loses against RPlayer" begin
        o_wins, x_wins, n_ties = simulation(; m = 20, n = 3)
        @test x_wins == 0
        @test o_wins + n_ties == 20
    end
end

@testset "Display helpers" begin
    g = Game(3)
    move!(g, 0, :X)
    s = sprint(show, g)
    @test occursin("X", s)
    sn = sprint(show_num, g)
    @test occursin("0", sn) && occursin("8", sn)
end
