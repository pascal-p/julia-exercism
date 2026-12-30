#
# FSM implementation
#

abstract type State end

const StN = Union{State,Nothing}

# Transitions can either be explicit or implicit;
#    explicit transitions are triggered by an input signal and
#    implicit transitions by the internal state of the system (that is, the current state).
# Implicit transitions thus represent "automatic" or sequenced states that are generally processed between explicit transitions
# (although they can also be used to provide an optional path when no valid transition exists for a given input signal).

macro add_state_fields()
    ## transitions: from this state to other state(s), can be empty
    ## implicit: optional automatic transition target state
    ## label: human-readable description of the state
    esc(:(transitions::Dict{Symbol,DataType};
    implicit::StN;
    label::String))
end

struct Ready <: State
    @add_state_fields()
end

struct Waiting <: State
    @add_state_fields()
end

struct Dispense <: State
    @add_state_fields()
end

struct Refunding <: State
    @add_state_fields()
end

struct Exit <: State
    @add_state_fields()
end

## constructors
Ready() =
    Ready(Dict(:deposit => Waiting, :quit => Exit), nothing, "Vending machine is ready.")

Waiting() =
    Waiting(Dict(:select => Dispense, :refund => Refunding), nothing, "Waiting with funds.")

Dispense() = Dispense(Dict(:remove => Ready), nothing, "Thank you! Product dispensed.")

Refunding() = Refunding(
    Dict{Symbol,DataType}(),
    Ready(),                 ## implicit transition
    "Please take refund.",
)

Exit() = Exit(Dict{Symbol,DataType}(), nothing, "Halting.")

"""
    genstate(::Type{S}) where {S<:State}

Instantiate a concrete `State` subtype `S`.
"""
genstate(::Type{S}) where {S<:State} = S()

"""
    isimplicit(s::State) -> Bool

Return `true` if `s` defines an automatic (implicit) transition to another state.
"""
isimplicit(s::State) = !isnothing(s.implicit)

"""
    quitting(s::State) -> Bool

Return `true` if `s` is a terminal state (`Exit`).
"""
quitting(_::State) = false
quitting(_::Exit) = true

"""
    next_state!(s::State, transition::Union{Symbol,AbstractString})

Return the target state type for `transition` from `s`, or `nothing` if the transition is undefined.
"""
next_state!(s::State, transition::Symbol) = get(s.transitions, transition, nothing)
next_state!(s::State, transition::AbstractString) = next_state!(s, Symbol(transition))

"""
    labelinput(state::State)

Prompt on stdout for a transition from `state` and return the next state type.
"""
function labelinput(state::State)
    choices = [
        (sym, first(str), str[nextind(str, firstindex(str)):end]) for
        sym ∈ keys(state.transitions) for str ∈ (String(sym),)
    ]
    prompt = string(
        state.label,
        join([" ($(head))$(tail)" for (_, head, tail) ∈ choices], ","),
        "? ",
    )
    print(prompt)

    while true
        choice = readline()
        if !isempty(choice)
            ix = findfirst(c -> c[2] == first(choice), choices)
            !isnothing(ix) && return next_state!(state, choices[ix][1])
        end
        eof(stdin) && return nothing
        print("redo: ", prompt)
    end
end

"""
    runsim(state::State)

Run the interactive vending machine state machine starting at `state` until a terminal state is reached.
"""
function runsim(state::State)
    while true
        if isimplicit(state)
            println(state.label)
            state = state.implicit
        elseif quitting(state)
            println(state.label)
            break
        else
            next_st = labelinput(state)
            isnothing(next_st) && break
            state = genstate(next_st)
        end
    end
end

# julia> runsim(Refunding())
# Please take refund.
# Vending machine is ready. (d)eposit, (q)uit? d
# Waiting with funds. (s)elect, (r)efund? s
# Thank you! Product dispensed. (r)emove? r
# Vending machine is ready. (d)eposit, (q)uit? q
# Halting.

# julia> runsim(Ready())
# Vending machine is ready. (d)eposit, (q)uit? d
# Waiting with funds. (s)elect, (r)efund? s
# Thank you! Product dispensed. (r)emove? q
# redo: Thank you! Product dispensed. (r)emove? r
# Vending machine is ready. (d)eposit, (q)uit? q
# Halting.
