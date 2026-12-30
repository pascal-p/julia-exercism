using Test

include("react.jl");
const T = Int64

@testset "InputCell" begin
    @testset "InputCell init" begin
        input = InputCell{T}(10)
        @test input.value == 10
    end

    @testset "InputCell update" begin
        input = InputCell{T}(10)
        input.value = 42

        @test input.value == 42
    end
end

@testset "ComputeCell" begin
    @testset "ComputeCell initial value" begin
        input = InputCell{T}(41)
        output = ComputeCell{T}([input], inputs -> inputs[1] + 1)

        @test input.value == 41
        @test output.value == 42
    end

    @testset "ComputeCells take inputs in right order" begin
        one = InputCell{T}(1)
        two = InputCell{T}(2)
        output = ComputeCell{T}([one, two], inputs -> inputs[1] + inputs[2] * 10)

        @test output.value == 21
    end

    @testset "ComputeCells update value when dependencies are changed" begin
        one = InputCell{T}(1)
        two = InputCell{T}(2)
        output = ComputeCell{T}([one, two], inputs -> inputs[1] + inputs[2] * 10)

        @test output.value == 21

        one.value = 5
        @test output.value == 25
    end

    @testset "ComputeCells can depend on other ComputeCells" begin
        inp = InputCell{T}(1)
        times_2 = ComputeCell{T}([inp], inputs -> inputs[1] * 2)
        times_30 = ComputeCell{T}([inp], inputs -> inputs[1] * 30)
        output = ComputeCell{T}([times_2, times_30], inputs -> inputs[1] + inputs[2])

        @test output.value == 32
        inp.value = 10
        @test output.value == 320
    end
end

@testset "ComputeCell with callbacks" begin
    @testset "ComputeCells fire callbacks" begin
        inp = InputCell{T}(1)
        output = ComputeCell{T}([inp], inputs -> inputs[1] + 1)
        obs = []
        cb = value -> push!(obs, value)
        add_callback(output, cb)

        inp.value = 3
        @test obs[end] == 4
        @test output.value == 4
    end

    @testset "ComputeCells only fire callbacks on change" begin
        inp = InputCell{T}(1)
        output = ComputeCell{T}([inp], inputs -> inputs[1] < 3 ? 111 : 222)
        obs = []
        cb = value -> push!(obs, value)
        add_callback(output, cb)

        inp.value = 2
        @test length(obs) == 0

        inp.value = 3
        @test obs[end] == 222
    end

    @testset "ComputeCells do not report already reported values" begin
        inp = InputCell{T}(1)
        output = ComputeCell{T}([inp], inputs -> inputs[1] + 1)
        obs = []
        cb = value -> push!(obs, value)
        add_callback(output, cb)

        inp.value = 2
        @test obs[end] == 3

        inp.value = 3
        @test obs[end] == 4
    end

    @testset "ComputeCells can fire from multiple cells" begin
        inp = InputCell{T}(1)
        inc = ComputeCell{T}([inp], inputs -> inputs[1] + 1)
        dec = ComputeCell{T}([inp], inputs -> inputs[1] - 1)

        cb1_obs, cb2_obs = [], []
        cb1 = value -> push!(cb1_obs, value)
        cb2 = value -> push!(cb2_obs, value)

        add_callback(inc, cb1)
        add_callback(dec, cb2)
        # add_callback.(output, [cb1 cb2])

        inp.value = 10
        @test cb1_obs[end] == 11
        @test cb2_obs[end] == 9
    end

    @testset "ComputeCells callbacks can be added and removed" begin
        inp = InputCell{T}(1)
        inc = ComputeCell{T}([inp], inputs -> inputs[1] + 1)

        cb1_obs, cb2_obs, cb3_obs = [], [], []
        cb1 = value -> push!(cb1_obs, value)
        cb2 = value -> push!(cb2_obs, value)
        cb3 = value -> push!(cb3_obs, value)

        add_callback(inc, cb1)
        add_callback(inc, cb2)

        inp.value = 31
        @test cb1_obs[end] == 32
        @test cb2_obs[end] == 32

        remove_callback(inc, cb1)
        add_callback(inc, cb3)

        inp.value = 41
        @test cb2_obs[end] == 42
        @test cb3_obs[end] == 42

        @test length(cb1_obs) == 1
    end

    @testset "ComputeCells: removing callback mulitple times" begin
        inp = InputCell{T}(1)
        inc = ComputeCell{T}([inp], inputs -> inputs[1] + 1)
        cb1_obs, cb2_obs = [], []
        cb1 = value -> push!(cb1_obs, value)
        cb2 = value -> push!(cb2_obs, value)

        add_callback(inc, cb1)
        add_callback(inc, cb2)
        remove_callback(inc, cb1)
        remove_callback(inc, cb1)
        remove_callback(inc, cb1)

        inp.value = 41
        @test length(cb1_obs) == 0
        @test cb2_obs[end] == 42
    end

    @testset "ComputeCells: callbacks should only be called once" begin
        # Guard against incorrect implementations which call a callback
        # function multiple times when multiple dependencies change
        inp = InputCell{T}(1)
        inc = ComputeCell{T}([inp], inputs -> inputs[1] + 1)
        dec1 = ComputeCell{T}([inp], inputs -> inputs[1] - 1)
        dec2 = ComputeCell{T}([dec1], inputs -> inputs[1] - 1)
        output = ComputeCell{T}([inc, dec2], inputs -> inputs[1] * inputs[2])
        obs = []
        cb = value -> push!(obs, value)

        add_callback(output, cb)

        inp.value = 4
        @test obs == [10]
    end

    @testset "ComputeCells: callbacks not called so long as the output is not changed" begin
        # Guard against incorrect implementations which call callbacks
        # if dependencies change but output value doesn't change
        inp = InputCell{T}(1)
        inc = ComputeCell{T}([inp], inputs -> inputs[1] + 1)
        dec = ComputeCell{T}([inp], inputs -> inputs[1] - 1)
        always_2 = ComputeCell{T}([inc, dec], inputs -> inputs[1] - inputs[2])
        obs = []
        cb = value -> push!(obs, value)

        add_callback(always_2, cb)
        inp.value = 2
        inp.value = 3
        inp.value = 4
        inp.value = 5

        @test length(obs) == 0
    end
end

@testset "Edge cases" begin
    @testset "Asymmetric diamond with invariant output does not fire callbacks" begin
        inp = InputCell{T}(1)
        inc = ComputeCell{T}([inp], inputs -> inputs[1] + 1)
        dec1 = ComputeCell{T}([inp], inputs -> inputs[1] - 1)
        dec2 = ComputeCell{T}([dec1], inputs -> inputs[1] - 1)
        always_3 = ComputeCell{T}([inc, dec2], inputs -> inputs[1] - inputs[2])

        obs = Int[]
        add_callback(always_3, v -> push!(obs, v))

        for x ∈ 2:5
            inp.value = x
        end
        @test always_3.value == 3
        @test isempty(obs)
    end

    @testset "Multi-layer diamond fires callbacks once with no glitches" begin
        inp = InputCell{T}(1)
        b = ComputeCell{T}([inp], xs -> xs[1] * 2)
        c = ComputeCell{T}([inp], xs -> xs[1] + 10)
        d = ComputeCell{T}([b, c], xs -> xs[1] + xs[2])
        e = ComputeCell{T}([b, d], xs -> xs[1] + xs[2])

        obs_d = Int[]
        obs_e = Int[]
        add_callback(d, v -> push!(obs_d, v))
        add_callback(e, v -> push!(obs_e, v))

        inp.value = 5
        # b = 10, c = 15, d = 25, e = 35
        @test d.value == 25
        @test e.value == 35
        @test obs_d == [25]
        @test obs_e == [35]
    end

    @testset "Callbacks observe consistent stable state across cells" begin
        inp = InputCell{T}(1)
        fast = ComputeCell{T}([inp], xs -> xs[1] + 1)
        slow1 = ComputeCell{T}([inp], xs -> xs[1] * 2)
        slow2 = ComputeCell{T}([slow1], xs -> xs[1] * 3)

        seen = Tuple{Int,Int}[]
        add_callback(fast, v -> push!(seen, (v, slow2.value)))

        inp.value = 10
        @test seen == [(11, 60)]
    end

    @testset "Duplicate input cell in ComputeCell" begin
        inp = InputCell{T}(3)
        doubled = ComputeCell{T}([inp, inp], xs -> xs[1] + xs[2])
        obs = Int[]
        add_callback(doubled, v -> push!(obs, v))

        @test doubled.value == 6
        inp.value = 7
        @test doubled.value == 14
        @test obs == [14]
    end

    @testset "No-op update and value round-trip" begin
        inp = InputCell{T}(1)
        out = ComputeCell{T}([inp], xs -> xs[1] * 2)
        obs = Int[]
        add_callback(out, v -> push!(obs, v))

        inp.value = 1
        @test isempty(obs)
        inp.value = 2
        inp.value = 1
        @test obs == [4, 2]
    end

    @testset "Type conversion on setproperty! and non-integer cells" begin
        inp = InputCell{Int64}(1)
        inp.value = Int32(5)
        @test inp.value === Int64(5)

        f_in = InputCell(1.5)
        f_out = ComputeCell([f_in], xs -> xs[1] * 2.0)
        @test f_out.value == 3.0
        f_in.value = 2.5
        @test f_out.value == 5.0
    end
end
