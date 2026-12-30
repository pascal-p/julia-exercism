using Test

include("zebra_puzzle.jl")

@testset "zebra puzzle solution" begin
    @test drinks_water() == "Norwegian"
    @test owns_zebra() == "Japanese"

    solutions = solve()
    @test length(solutions) == 1

    sol = only(solutions)
    @test length(sol) == 5

    nats = [h.nationality for h ∈ sol]
    cols = [h.color for h ∈ sol]
    drinks = [h.drink for h ∈ sol]
    smokes = [h.smoke for h ∈ sol]
    pets = [h.pet for h ∈ sol]

    # Verify all 15 clues on the returned solution
    @test eq("English", nats, "Red", cols)                # 2
    @test eq("Spaniard", nats, "Dog", pets)               # 3
    @test eq("Coffee", drinks, "Green", cols)             # 4
    @test eq("Ukrainian", nats, "Tea", drinks)            # 5
    @test findfirst(==("Green"), cols) - findfirst(==("Ivory"), cols) == 1  # 6
    @test eq("Old Gold", smokes, "Snails", pets)          # 7
    @test eq("Kools", smokes, "Yellow", cols)             # 8
    @test drinks[3] == "Milk"                             # 9
    @test nats[1] == "Norwegian"                          # 10
    @test adj("Chesterfields", smokes, "Fox", pets)       # 11
    @test adj("Kools", smokes, "Horse", pets)             # 12
    @test eq("Lucky Strike", smokes, "Orange Juice", drinks) # 13
    @test eq("Japanese", nats, "Parliaments", smokes)     # 14
    @test adj("Norwegian", nats, "Blue", cols)            # 15

    # Verify water drinker and zebra owner match the full solution
    @test nats[findfirst(==("Water"), drinks)] == "Norwegian"
    @test nats[findfirst(==("Zebra"), pets)] == "Japanese"
end

@testset "helper edge cases" begin
    @testset "permutations" begin
        @test permutations(Int[]) == [Int[]]
        @test permutations([42]) == [[42]]
        @test permutations([1, 2]) == [[1, 2], [2, 1]]
        p3 = permutations([1, 2, 3])
        @test length(p3) == 6
        @test length(unique(p3)) == 6
        @test length(permutations([1, 2, 3, 4])) == 24
        # Positional permutations preserve multiplicity when inputs have duplicates
        @test length(permutations([1, 1, 2])) == 6
    end

    @testset "eq and adj" begin
        xs = ["a", "b", "c"]
        ys = [10, 20, 30]
        @test eq("a", xs, 10, ys)
        @test !eq("a", xs, 20, ys)
        @test !eq("missing", xs, 10, ys)
        @test !eq("a", xs, 99, ys)

        @test adj("a", xs, 20, ys)
        @test adj("b", xs, 10, ys)
        @test !adj("a", xs, 30, ys)
        @test !adj("a", xs, 10, ys)
        @test !adj("missing", xs, 10, ys)
        @test !adj("a", xs, 99, ys)
    end
end
