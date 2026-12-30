using Test

include("./fsm.jl")

@testset "States" begin
    for state ∈ (Ready, Waiting, Dispense, Refunding, Exit)
        @test genstate(state) !== nothing
    end

    for state ∈ (Ready, Waiting, Dispense, Refunding)
        @eval begin
            @test !quitting($state())
        end
    end

    @test quitting(Exit())
end


@testset "Ready -> Waiting by :deposit transition" begin
    ready_st = genstate(Ready)

    @test :deposit ∈ keys(ready_st.transitions) |> collect
    @test next_state!(ready_st, :deposit) == Waiting
end


@testset "Ready undefined transition" begin
    ready_st = genstate(Ready)
    @test next_state!(ready_st, :foo) === nothing
    @test next_state!(ready_st, "foo") === nothing
    @test next_state!(ready_st, SubString("foo", 1, 3)) === nothing
end


@testset "String and SubString transitions" begin
    ready_st = genstate(Ready)
    @test next_state!(ready_st, "deposit") == Waiting
    @test next_state!(ready_st, "quit") == Exit
    @test next_state!(ready_st, SubString("xdepositx", 2, 8)) == Waiting
    @test next_state!(ready_st, SubString("xquitx", 2, 5)) == Exit
end


@testset "All state transitions and implicit states" begin
    waiting_st = genstate(Waiting)
    @test next_state!(waiting_st, :select) == Dispense
    @test next_state!(waiting_st, :refund) == Refunding
    @test next_state!(waiting_st, :deposit) === nothing
    @test !isimplicit(waiting_st)

    dispense_st = genstate(Dispense)
    @test next_state!(dispense_st, :remove) == Ready
    @test next_state!(dispense_st, :refund) === nothing
    @test !isimplicit(dispense_st)

    refund_st = genstate(Refunding)
    @test isimplicit(refund_st)
    @test refund_st.implicit isa Ready
    @test next_state!(refund_st, :remove) === nothing
    @test next_state!(refund_st, "remove") === nothing

    exit_st = genstate(Exit)
    @test quitting(exit_st)
    @test !isimplicit(exit_st)
    @test isempty(exit_st.transitions)
    @test next_state!(exit_st, :quit) === nothing
    @test next_state!(exit_st, "quit") === nothing

    @test !isimplicit(genstate(Ready))
end


@testset "From Ready through Refunding to Exit" begin
    st = genstate(Ready)
    st = genstate(next_state!(st, :deposit))
    @test st isa Waiting
    st = genstate(next_state!(st, :refund))
    @test st isa Refunding
    @test isimplicit(st)
    st = st.implicit
    @test st isa Ready
    st = genstate(next_state!(st, :quit))
    @test st isa Exit
    @test quitting(st)
end


@testset "From Ready to Exit" begin
    ready_st = genstate(Ready)
    next_st = next_state!(ready_st, :deposit)
    @test next_st == Waiting

    waiting_st = genstate(next_st)
    next_st = next_state!(waiting_st, :select)
    @test next_st == Dispense

    dispense_st = genstate(next_st)
    next_st = next_state!(dispense_st, :remove)
    @test next_st == Ready

    ready_st = genstate(next_st)
    next_st = next_state!(ready_st, :quit)
    @test next_st == Exit
end
