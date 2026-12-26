using Test

include("satellite.jl")

@testset "Empty tree" begin
    preorder = []
    inorder = []

    expected = nothing
    @test tree_from_traversals(preorder, inorder) == expected
end

@testset "Tree with one item" begin
    preorder = ["a"]
    inorder = ["a"]

    expected = Node{String}("a")
    @test tree_from_traversals(preorder, inorder) == expected
end

@testset "Tree with many items/1" begin
    preorder = ["a", "i", "x", "f", "r"]
    inorder = ["i", "a", "f", "x", "r"]

    expected = Node{String}(
        "a",
        l = Node{String}("i"),
        r = Node{String}("x"; l = Node{String}("f"), r = Node{String}("r")),
    )
    @test tree_from_traversals(preorder, inorder) == expected
end

@testset "Tree with many items/2" begin
    preorder = ["f", "b", "a", "d", "c", "e", "g", "i", "h"]
    inorder = ["a", "b", "c", "d", "e", "f", "g", "h", "i"]

    expected = Node{String}(
        "f",
        l = Node{String}(
            "b";
            l = Node{String}("a"),
            r = Node{String}("d"; l = Node{String}("c"), r = Node{String}("e")),
        ),
        r = Node{String}(
            "g";
            l = nothing,
            r = Node{String}("i"; l = Node{String}("h"), r = nothing),
        ),
    )
    @test tree_from_traversals(preorder, inorder) == expected
end



@testset "Tree with many items/3" begin
    preorder = ["+", "*", "a", "-", "b", "c", "/", "d", "e"]
    inorder = ["a", "*", "b", "-", "c", "+", "d", "/", "e"]

    expected = Node{String}(
        "+",
        l = Node{String}(
            "*";
            l = Node{String}("a"),
            r = Node{String}("-"; l = Node{String}("b"), r = Node{String}("c")),
        ),
        r = Node{String}("/"; l = Node{String}("d"), r = Node{String}("e")),
    )
    @test tree_from_traversals(preorder, inorder) == expected
end

@testset "reject traversals of different length" begin
    preorder = ["a", "b", "c", "d"]
    inorder = ["a", "b", "c"]

    @test_throws ArgumentError tree_from_traversals(preorder, inorder)
end

@testset "reject inconsistent traversals of same length" begin
    preorder = ["a", "b", "c", "d"]
    inorder = ["a", "x", "y", "z"]

    @test_throws ArgumentError tree_from_traversals(preorder, inorder)
end

@testset "reject traversals with repeated items" begin
    @test_throws ArgumentError tree_from_traversals(
        ["a", "b", "c", "d"],
        ["a", "b", "c", "a"],
    )
    @test_throws ArgumentError tree_from_traversals(["a", "b", "a"], ["b", "a", "a"])
    @test_throws ArgumentError tree_from_traversals(["a", "b", "a"], ["a", "b", "c"])
    @test_throws ArgumentError tree_from_traversals(["b", "a", "b"], ["a", "b", "c"])
    # Single-side duplicate must be caught as repeated values, not a missing-root error
    err = try
        tree_from_traversals(["a", "b", "a"], ["a", "b", "c"])
        nothing
    catch e
        e
    end
    @test err isa ArgumentError && occursin("repeated", lowercase(err.msg))
end

@testset "degenerate and skewed trees" begin
    # Left-skewed tree
    expected_left = Node{String}(
        "a";
        l = Node{String}("b"; l = Node{String}("c"; l = Node{String}("d"))),
    )
    @test tree_from_traversals(["a", "b", "c", "d"], ["d", "c", "b", "a"]) == expected_left

    # Right-skewed tree
    expected_right = Node{String}(
        "a";
        r = Node{String}("b"; r = Node{String}("c"; r = Node{String}("d"))),
    )
    @test tree_from_traversals(["a", "b", "c", "d"], ["a", "b", "c", "d"]) == expected_right

    # Zig-zag tree
    expected_zigzag = Node{String}(
        "a";
        l = Node{String}("b"; r = Node{String}("c"; l = Node{String}("d"))),
    )
    @test tree_from_traversals(["a", "b", "c", "d"], ["b", "d", "c", "a"]) ==
          expected_zigzag
end

@testset "additional invalid traversals" begin
    # Empty vs non-empty
    @test_throws ArgumentError tree_from_traversals(String[], ["a"])
    @test_throws ArgumentError tree_from_traversals(["a"], String[])

    # Shorter preorder than inorder
    @test_throws ArgumentError tree_from_traversals(["a", "b"], ["b", "a", "r"])

    # Same elements in an impossible traversal order
    @test_throws ArgumentError tree_from_traversals(["a", "b", "c"], ["c", "a", "b"])
    @test_throws ArgumentError tree_from_traversals(
        ["a", "b", "c", "d"],
        ["d", "b", "a", "c"],
    )

    # Mismatched signed/unsigned elements must throw ArgumentError, not InexactError
    @test_throws ArgumentError tree_from_traversals(UInt8[1, 2], Int8[-1, 2])
    @test_throws ArgumentError tree_from_traversals(Int8[-1, 2], UInt8[1, 2])
    @test_throws ArgumentError tree_from_traversals(UInt8[200, 1], Int8[1, 2])
end

@testset "generic inputs and Node equality" begin
    # Integer and Char traversals + outer Node constructor
    @test tree_from_traversals([1, 2, 3], [2, 1, 3]) == Node(1; l = Node(2), r = Node(3))
    @test tree_from_traversals(['a', 'b', 'c'], ['b', 'a', 'c']) ==
          Node('a'; l = Node('b'), r = Node('c'))

    # AbstractVector views and ranges
    pre = [10, 20, 30, 40]
    ino = [20, 10, 40, 30]
    @test tree_from_traversals(@view(pre[1:4]), @view(ino[1:4])) ==
          Node(10; l = Node(20), r = Node(30; l = Node(40)))
    @test tree_from_traversals(1:3, 1:3) == Node(1; r = Node(2; r = Node(3)))

    # Mixed element types
    t_mixed = tree_from_traversals(Int32[1, 2, 3], Int64[2, 1, 3])
    @test t_mixed == Node(1; l = Node(2), r = Node(3))
    @test hash(t_mixed) == hash(Node(1; l = Node(2), r = Node(3)))

    # Empty traversals with mismatched element types
    @test isnothing(tree_from_traversals(String[], Any[]))

    # Mutable element types (structural equality)
    t_mut = tree_from_traversals([[1], [2]], [[2], [1]])
    @test t_mut == Node([1]; l = Node([2]))
    @test hash(t_mut) == hash(Node([1]; l = Node([2])))

    # Nothing and missing element values
    @test tree_from_traversals([nothing], [nothing]) == Node(nothing)
    t_miss = tree_from_traversals([1, missing], [missing, 1])
    @test isequal(t_miss, Node(1; l = Node(missing)))
    @test ismissing(t_miss == Node(1; l = Node(missing)))
    @test (t_miss == Node(2; l = Node(missing))) === false
end
