using Test

include("zipper.jl")

# abstract type TreeType end
const DATATYPE = Union{<: Integer,Nothing,TreeNode}
const DICTTYPE = Dict{Symbol,DATATYPE}

function set_initial_dict()
    Dict(
        :value => 1,
        :left => Dict(
            :value => 2,
            :left => nothing,
            :right => Dict(:value => 3, :left => nothing, :right => nothing),
        ),
        :right => Dict(:value => 4, :left => nothing, :right => nothing),
    )
end


@testset "data is retained/1" begin
    initial = TreeNode(
        1,
        left = TreeNode(
            2;
            left = nothing,
            right = TreeNode(3; left = nothing, right = nothing),
        ),
        right = TreeNode(4; left = nothing, right = nothing),
    )

    expected = TreeNode(
        1,
        left = TreeNode(
            2;
            left = nothing,
            right = TreeNode(3; left = nothing, right = nothing),
        ),
        right = TreeNode(4; left = nothing, right = nothing),
    )

    zipper = from_tree(initial)
    actual = to_tree(zipper)
    @test actual == expected
end

@testset "data is retained/2" begin
    initial = set_initial_dict()

    expected = TreeNode(
        1,
        left = TreeNode(
            2;
            left = nothing,
            right = TreeNode(3; left = nothing, right = nothing),
        ),
        right = TreeNode(4; left = nothing, right = nothing),
    )

    zipper = from_tree(initial)
    actual = to_tree(zipper)
    @test actual == expected
end

@testset "data is retained/3" begin
    initial = set_initial_dict()

    expected = Dict(
        :value => 1,
        :left => Dict(
            :value => 2,
            :left => nothing,
            :right => Dict(:value => 3, :left => nothing, :right => nothing),
        ),
        :right => Dict(:value => 4, :left => nothing, :right => nothing),
    )

    zipper = from_tree(initial)
    actual = to_dict(zipper)
    @test actual == expected
end

@testset "left/right and value" begin
    initial = TreeNode(
        1,
        left = TreeNode(
            2;
            left = nothing,
            right = TreeNode(3; left = nothing, right = nothing),
        ),
        right = TreeNode(4; left = nothing, right = nothing),
    )

    zipper = from_tree(initial)
    actual = left!(zipper) |> right! |> value
    @test actual == 3
end

@testset "dead end" begin
    initial = TreeNode(
        1,
        left = TreeNode(
            2;
            left = nothing,
            right = TreeNode(3; left = nothing, right = nothing),
        ),
        right = TreeNode(4; left = nothing, right = nothing),
    )

    zipper = from_tree(initial)
    actual = left!(zipper) |> left!
    @test actual === nothing
end

@testset "tree from deep focus" begin
    initial = set_initial_dict()

    expected = Dict(
        :value => 1,
        :left => Dict(
            :value => 2,
            :left => nothing,
            :right => Dict(:value => 3, :left => nothing, :right => nothing),
        ),
        :right => Dict(:value => 4, :left => nothing, :right => nothing),
    )

    zipper = from_tree(initial)
    actual = left!(zipper) |> right! |> to_dict
    @test actual == expected
end

@testset "tree from deep and reset focus" begin
    initial = set_initial_dict()

    expected = 1
    zipper = from_tree(initial)
    actual = left!(zipper) |> right! |> reset! |> value
    @test actual == expected
end

@testset "traversing up from to" begin
    initial = set_initial_dict()

    zipper = from_tree(initial)
    actual = up!(zipper)
    @test actual === nothing
end

@testset "traversing up from top reset" begin
    initial = set_initial_dict()
    expected = 1

    zipper = from_tree(initial)
    @test up!(zipper) === nothing

    actual = reset!(zipper) |> value
    @test actual == expected
end

@testset "left up right up left right" begin
    initial = set_initial_dict()
    zipper = from_tree(initial)

    actual = left!(zipper) |> up! |> right! |> up! |> left! |> right! |> value
    @test actual == 3
end

@testset "set value" begin
    initial = set_initial_dict()
    new_value = 5
    expected = Dict(
        :value => 1,
        :left => Dict(
            :value => new_value,
            :left => nothing,
            :right => Dict(:value => 3, :left => nothing, :right => nothing),
        ),
        :right => Dict(:value => 4, :left => nothing, :right => nothing),
    )

    zipper = from_tree(initial)
    actual = left!(zipper) |> z -> set_value(z, new_value) |> to_dict
    @test actual == expected
end

@testset "set value after traversing up" begin
    initial = set_initial_dict()
    new_value = 5
    expected = Dict(
        :value => 1,
        :left => Dict(
            :value => new_value,
            :left => nothing,
            :right => Dict(:value => 3, :left => nothing, :right => nothing),
        ),
        :right => Dict(:value => 4, :left => nothing, :right => nothing),
    )

    zipper = from_tree(initial)
    actual = left!(zipper) |> right! |> up! |> z -> set_value(z, new_value) |> to_dict
    @test actual == expected
end

@testset "set left with leaf" begin
    initial = set_initial_dict()
    new_value = Dict(:value => 5, :left => nothing, :right => nothing)
    expected = Dict(
        :value => 1,
        :left => Dict(
            :value => 2,
            :left => new_value,
            :right => Dict(:value => 3, :left => nothing, :right => nothing),
        ),
        :right => Dict(:value => 4, :left => nothing, :right => nothing),
    )

    zipper = from_tree(initial)
    tn = TreeNode(new_value[:value])
    actual = left!(zipper) |> z -> set_left!(z, tn) |> to_dict
    @test actual == expected
end

@testset "set right with null" begin
    initial = set_initial_dict()
    expected = Dict(
        :value => 1,
        :left => Dict(:value => 2, :left => nothing, :right => nothing),
        :right => Dict(:value => 4, :left => nothing, :right => nothing),
    )

    zipper = from_tree(initial)
    actual = left!(zipper) |> z -> set_right!(z, nothing) |> to_dict
    @test actual == expected
end

@testset "set right with subtree" begin
    initial = set_initial_dict()
    d = Dict(
        :value => 6,
        :left => Dict(:value => 7, :left => nothing, :right => nothing),
        :right => Dict(:value => 8, :left => nothing, :right => nothing),
    )

    expected = Dict(
        :value => 1,
        :left => Dict(
            :value => 2,
            :left => nothing,
            :right => Dict(:value => 3, :left => nothing, :right => nothing),
        ),
        :right => d,
    )

    zipper = from_tree(initial)
    tn = TreeNode(d)
    actual = set_right!(zipper, tn) |> to_dict
    @test actual == expected
end

@testset "set value on deep focus" begin
    initial = set_initial_dict()
    new_value = 5
    expected = Dict(
        :value => 1,
        :left => Dict(
            :value => 2,
            :left => nothing,
            :right => Dict(:value => new_value, :left => nothing, :right => nothing),
        ),
        :right => Dict(:value => 4, :left => nothing, :right => nothing),
    )

    zipper = from_tree(initial)
    actual = left!(zipper) |> right! |> z -> set_value(z, new_value) |> to_dict
    @test actual == expected
end

@testset "different paths to same zipper" begin
    initial = set_initial_dict()

    actual = from_tree(initial) |> left! |> up! |> right! |> to_dict
    final = set_initial_dict()

    expected = from_tree(initial) |> right! |> to_dict
    @test actual == expected
end

@testset "edge cases and bugs" begin
    @testset "up! works on TreeNode-constructed trees" begin
        t = TreeNode(1; left = TreeNode(2; right = TreeNode(3)), right = TreeNode(4))
        z = from_tree(t)
        @test (left!(z) |> right! |> up! |> value) == 2
        @test (up!(z) |> value) == 1
        @test up!(z) === nothing
    end

    @testset "up! works after set_left! and set_right!" begin
        d = set_initial_dict()
        z = from_tree(d)
        set_left!(z, TreeNode(10; left = TreeNode(11)))
        @test (left!(z) |> left! |> up! |> value) == 10
        @test (up!(z) |> value) == 1

        set_right!(z, TreeNode(20))
        @test (right!(z) |> up! |> value) == 1
    end

    @testset "show does not stack overflow on parent-linked tree" begin
        z = from_tree(set_initial_dict())
        s = sprint(show, to_tree(z))
        @test occursin("1", s)
        @test occursin("3", s)
    end

    @testset "navigation after dead end returns nothing" begin
        z = from_tree(set_initial_dict())
        @test (left!(z) |> left!) === nothing
        @test left!(z) === nothing
        @test right!(z) === nothing
        @test up!(z) === nothing
        @test value(z) === nothing
        @test_throws ArgumentError set_value(z, 99)
        @test_throws ArgumentError set_left!(z, TreeNode(99))
        @test_throws ArgumentError set_right!(z, TreeNode(99))
    end

    @testset "from_tree does not alias caller TreeNode" begin
        original = TreeNode(1; left = TreeNode(2), right = TreeNode(4))
        z = from_tree(original)
        left!(z) |> z -> set_value(z, 99)
        @test original.left.data == 2
    end

    @testset "empty and invalid trees" begin
        z = from_tree(nothing)
        @test value(z) === nothing
        @test to_tree(z) === nothing
        @test to_dict(z) === nothing
        @test_throws ArgumentError from_tree("not a tree")
    end

    @testset "zipper equality" begin
        initial = set_initial_dict()
        z1 = from_tree(initial) |> left! |> up! |> right!
        z2 = from_tree(initial) |> right!
        @test z1 == z2
    end
end
