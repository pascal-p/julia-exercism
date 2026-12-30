const OPS = (:+, :-)
const NVALUES = 10  # digits 0..9

"""
    Eq(op::Symbol, lhs::AbstractVector{<:AbstractString}, rhs::AbstractString)

Represent a cryptarithmetic equation `op(lhs...) == rhs`, where `op ∈ (:+, :-)` and
each word is stored as a `Vector{Char}`.
"""
struct Eq
    op::Symbol
    lhs::Vector{Vector{Char}}
    rhs::Vector{Char}

    function Eq(op::Symbol, lhs::AbstractVector{<:AbstractString}, rhs::AbstractString)
        op ∈ OPS || throw(ArgumentError("Unsupported operator $op; expected one of $OPS"))
        length(lhs) ≥ 2 || throw(ArgumentError("Expected at least 2 operands on LHS"))
        new(op, [collect(w) for w ∈ lhs], collect(rhs))
    end
end

"""
    Env(assign::Dict{Char,Int}, poss::Dict{Char,Vector{Int}})

Hold the variable-to-digit assignment (`-1` when unassigned) and each variable's domain
of permitted digits.
"""
struct Env
    assign::Dict{Char,Int}
    poss::Dict{Char,Vector{Int}}

    function Env(assign::Dict{Char,Int}, poss::Dict{Char,Vector{Int}})
        length(assign) == length(poss) ||
            throw(ArgumentError("assign and poss must have the same length"))
        new(assign, poss)
    end
end

"""
    clear_assign!(env::Env) -> Env

Reset all variable assignments in `env` to `-1` (unassigned) and return `env`.
"""
function clear_assign!(env::Env)
    for var ∈ keys(env.assign)
        env.assign[var] = -1
    end
    env
end

"""
    read_input(expr::AbstractString) -> Tuple{Env,Eq}

Parse a prefix-notation cryptarithmetic equation such as `"==(+(SEND, MORE), MONEY)"`
into an `(Env, Eq)` pair. Leading letters of multi-digit words are constrained to `1:9`;
single-digit words may take `0:9`.
"""
function read_input(expr::AbstractString)
    m = match(r"\A(==)\(([\+\-])\(([A-Z]+(?:,\s*[A-Z]+)+)\),\s*([A-Z]+)\)\z", expr)
    m === nothing && throw(ArgumentError("Invalid cryptarithmetic expression: $expr"))

    op_str, lhs_str, rhs_str = m[2], m[3], m[4]
    (op_str === nothing || lhs_str === nothing || rhs_str === nothing) &&
        throw(ArgumentError("Invalid cryptarithmetic expression: $expr"))

    op = Symbol(op_str)
    lhs = [strip(s) for s ∈ split(lhs_str, r",\s*")]
    pb = Eq(op, lhs, rhs_str)

    assign = Dict{Char,Int}()
    poss = Dict{Char,Vector{Int}}()
    for word ∈ pb.lhs
        _register_word!(word, assign, poss)
    end
    _register_word!(pb.rhs, assign, poss)

    (Env(assign, poss), pb)
end

function _register_word!(
    word::Vector{Char},
    assign::Dict{Char,Int},
    poss::Dict{Char,Vector{Int}},
)
    multi_digit = length(word) > 1
    for (ix, ch) ∈ enumerate(word)
        assign[ch] = -1
        if multi_digit && ix == 1
            poss[ch] = collect(1:(NVALUES-1))
        elseif !haskey(poss, ch)
            poss[ch] = collect(0:(NVALUES-1))
        end
    end
end

function _word_coeffs!(
    coeffs::Dict{Char,T},
    word::Vector{Char},
    sign::Int,
) where {T<:Integer}
    place = T(sign)
    for ix ∈ lastindex(word):-1:firstindex(word)
        ch = word[ix]
        coeffs[ch] = get(coeffs, ch, zero(T)) + place
        place *= T(10)
    end
end

function _build_coeffs(::Type{T}, pb::Eq) where {T<:Integer}
    coeffs = Dict{Char,T}()
    if pb.op == :+
        for word ∈ pb.lhs
            _word_coeffs!(coeffs, word, 1)
        end
    else
        _word_coeffs!(coeffs, pb.lhs[1], 1)
        for ix ∈ 2:length(pb.lhs)
            _word_coeffs!(coeffs, pb.lhs[ix], -1)
        end
    end
    _word_coeffs!(coeffs, pb.rhs, -1)
    coeffs
end

function _solve_linear(
    vars::Vector{Char},
    coeffs::Vector{T},
    nonzero::Vector{Bool},
) where {T<:Integer}
    n = length(vars)
    rem_pos = Vector{T}(undef, n + 1)
    rem_neg = Vector{T}(undef, n + 1)
    rem_pos[n+1] = zero(T)
    rem_neg[n+1] = zero(T)
    for kx ∈ n:-1:1
        c = coeffs[kx]
        rem_pos[kx] = rem_pos[kx+1] + (c > 0 ? c * T(9) : zero(T))
        rem_neg[kx] = rem_neg[kx+1] + (c < 0 ? c * T(9) : zero(T))
    end

    used = fill(false, NVALUES)
    digits = Vector{Int}(undef, n)

    function backtrack(kx::Int, acc::T)::Bool
        kx > n && return acc == zero(T)
        (acc + rem_pos[kx] < zero(T) || acc + rem_neg[kx] > zero(T)) && return false

        start_d = nonzero[kx] ? 1 : 0
        c = coeffs[kx]
        for d ∈ start_d:(NVALUES-1)
            used[d+1] && continue
            used[d+1] = true
            digits[kx] = d
            backtrack(kx + 1, acc + c * T(d)) && return true
            used[d+1] = false
        end
        false
    end

    backtrack(1, zero(T)) ? digits : nothing
end

function _solve_with_type(::Type{T}, env::Env, pb::Eq) where {T<:Integer}
    coeff_map = _build_coeffs(T, pb)
    vars = collect(keys(env.assign))
    sort!(vars; by = v -> abs(get(coeff_map, v, zero(T))), rev = true)
    coeffs = T[get(coeff_map, v, zero(T)) for v ∈ vars]
    nonzero = Bool[0 ∉ env.poss[v] for v ∈ vars]

    digits = _solve_linear(vars, coeffs, nonzero)
    digits === nothing && return (false, nothing)

    for (v, d) ∈ zip(vars, digits)
        env.assign[v] = d
    end
    (true, env.assign)
end

"""
    solve(env::Env, pb::Eq) -> Tuple{Bool,Union{Nothing,Dict{Char,Int}}}

Solve the cryptarithmetic puzzle `(env, pb)` by converting the equation into a linear
combination of variable coefficients and backtracking with signed suffix-bound pruning.
Returns `(true, env.assign)` when a valid assignment exists, or `(false, nothing)` otherwise.
"""
function solve(env::Env, pb::Eq)
    clear_assign!(env)
    length(env.assign) > NVALUES && return (false, nothing)

    max_len = max(maximum(length, pb.lhs), length(pb.rhs))
    max_len ≤ 30 ? _solve_with_type(Int128, env, pb) : _solve_with_type(BigInt, env, pb)
end
