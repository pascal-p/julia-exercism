using Test

include("inventory.jl")


@testset "create_inventory" begin
    @test create_inventory(["wood", "iron", "iron", "diamond", "diamond"]) ==
          Dict{String,UInt}("iron" => UInt(2), "diamond" => UInt(2), "wood" => UInt(1))
    @test create_inventory(String[]) == Dict{String,UInt}()
    @test create_inventory(String[]) isa Dict{String,UInt}
    @test create_inventory(["gold"]) == Dict{String,UInt}("gold" => UInt(1))
    @test create_inventory(@view ["wood", "iron", "iron"][2:3]) ==
          Dict{String,UInt}("iron" => UInt(2))
end

@testset "add_items" begin
    @test add_items!(
        Dict{String,UInt}("wood" => UInt(4), "iron" => UInt(2)),
        ["iron", "iron"],
    ) == Dict{String,UInt}("iron" => UInt(4), "wood" => UInt(4))

    @test add_items!(Dict{String,UInt}("wood" => UInt(4), "iron" => UInt(2)), ["gold"]) ==
          Dict{String,UInt}("gold" => UInt(1), "iron" => UInt(2), "wood" => UInt(4))

    @test add_items!(
        Dict{String,UInt}("wood" => UInt(4), "iron" => UInt(2), "gold" => UInt(1)),
        ["wood", "gold", "gold"],
    ) == Dict{String,UInt}("gold" => UInt(3), "iron" => UInt(2), "wood" => UInt(5))

    @test add_items!(
        Dict{String,UInt}("wood" => UInt(4), "iron" => UInt(2)),
        ["iron", "gold", "gold"],
    ) == Dict{String,UInt}("gold" => UInt(2), "iron" => UInt(3), "wood" => UInt(4))

    # Empty input and in-place mutation contract
    inv = Dict{String,UInt}("wood" => UInt(2))
    @test add_items!(inv, String[]) === inv
    @test inv == Dict{String,UInt}("wood" => UInt(2))
    @test add_items!(inv, ["iron"]) === inv
    @test inv == Dict{String,UInt}("wood" => UInt(2), "iron" => UInt(1))
    @test add_items!(Dict{String,UInt}(), ["coal"]) == Dict{String,UInt}("coal" => UInt(1))

    # Generic AbstractDict / AbstractVector inputs
    inv_int = Dict{String,Int}("wood" => 1)
    @test add_items!(inv_int, @view ["iron", "wood", "coal"][2:3]) === inv_int
    @test inv_int == Dict{String,Int}("wood" => 2, "coal" => 1)
end

@testset "decrement_items" begin
    @test decrement_items!(
        Dict{String,UInt}("iron" => UInt(3), "diamond" => UInt(4), "gold" => UInt(2)),
        ["iron", "iron", "diamond", "gold", "gold"],
    ) == Dict{String,UInt}("diamond" => UInt(3), "gold" => UInt(0), "iron" => UInt(1))

    # Decrement below 0 clamps at 0 (no UInt underflow)
    @test decrement_items!(
        Dict{String,UInt}("coal" => UInt(2), "wood" => UInt(1), "diamond" => UInt(2)),
        ["coal", "coal", "coal", "wood", "wood", "diamond"],
    ) == Dict{String,UInt}("coal" => UInt(0), "wood" => UInt(0), "diamond" => UInt(1))

    # Missing items are ignored and not inserted
    inv = Dict{String,UInt}("iron" => UInt(1))
    @test decrement_items!(inv, ["gold", "silver"]) === inv
    @test inv == Dict{String,UInt}("iron" => UInt(1))
    @test !haskey(inv, "gold")

    # Empty items and in-place mutation contract
    @test decrement_items!(inv, String[]) === inv
    @test decrement_items!(Dict{String,UInt}(), ["gold"]) == Dict{String,UInt}()

    # Generic AbstractDict / AbstractVector inputs
    inv_int = Dict{String,Int}("coal" => 1)
    @test decrement_items!(inv_int, @view ["coal", "coal", "wood"][1:3]) === inv_int
    @test inv_int == Dict{String,Int}("coal" => 0)
end

@testset "remove_items" begin
    @test remove_item!(
        Dict{String,UInt}("iron" => UInt(1), "diamond" => UInt(2), "gold" => UInt(1)),
        "wood",
    ) == Dict{String,UInt}("diamond" => UInt(2), "gold" => UInt(1), "iron" => UInt(1))

    @test remove_item!(
        Dict{String,UInt}("iron" => UInt(1), "diamond" => UInt(2), "gold" => UInt(1)),
        "diamond",
    ) == Dict{String,UInt}("gold" => UInt(1), "iron" => UInt(1))

    # Empty dict and in-place mutation contract
    inv = Dict{String,UInt}("iron" => UInt(1))
    @test remove_item!(inv, "missing") === inv
    @test remove_item!(inv, "iron") === inv
    @test inv == Dict{String,UInt}()
    @test remove_item!(Dict{String,UInt}(), "gold") == Dict{String,UInt}()

    # Generic AbstractDict input
    inv_int = Dict{String,Int}("coal" => 3, "wood" => 1)
    @test remove_item!(inv_int, "coal") === inv_int
    @test inv_int == Dict{String,Int}("wood" => 1)
end

@testset "list_inventory" begin
    @test list_inventory(
        Dict{String,UInt}(
            "coal" => UInt(15),
            "diamond" => UInt(3),
            "wood" => UInt(7),
            "silver" => UInt(0),
        ),
    ) == [("coal", UInt(15)), ("diamond", UInt(3)), ("wood", UInt(7))]

    # Matches README example ordering and zero filtering
    @test list_inventory(
        Dict{String,UInt}(
            "coal" => UInt(7),
            "wood" => UInt(11),
            "diamond" => UInt(2),
            "iron" => UInt(7),
            "silver" => UInt(0),
        ),
    ) == [("coal", UInt(7)), ("diamond", UInt(2)), ("iron", UInt(7)), ("wood", UInt(11))]

    # Empty and all-zero inventories return concrete empty Vector{Tuple{K,V}}
    @test list_inventory(Dict{String,UInt}()) == Tuple{String,UInt}[]
    @test list_inventory(Dict{String,UInt}()) isa Vector{Tuple{String,UInt}}
    @test list_inventory(Dict{String,UInt}("coal" => UInt(0), "iron" => UInt(0))) ==
          Tuple{String,UInt}[]
    @test list_inventory(Dict{String,UInt}("coal" => UInt(0))) isa
          Vector{Tuple{String,UInt}}

    # Generic AbstractDict input
    @test list_inventory(Dict{String,Int}("wood" => 2, "coal" => 0, "iron" => 5)) ==
          [("iron", 5), ("wood", 2)]
    @test list_inventory(Dict{String,Int}()) isa Vector{Tuple{String,Int}}
end
