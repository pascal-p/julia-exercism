module Model

using Parameters
import Base: ==

const Money = Float64
const DSF = Dict{String,Money}
const ZERO_TOL = 1e-9

"""
    NT(name; owes=Dict(), owed_by=Dict())

Core ledger record for a user storing `name`, amounts owed to others (`owes`),
and amounts owed by others (`owed_by`).
"""
@with_kw mutable struct NT
    name::String = ""
    owes::DSF = DSF()
    owed_by::DSF = DSF()

    function NT(name::AbstractString; owes::DSF = DSF(), owed_by::DSF = DSF())
        @assert calc_sum(owes) ≥ zero(Money) && calc_sum(owed_by) ≥ zero(Money)
        new(String(name), copy(owes), copy(owed_by))
    end
end

"""
    User(user::NT)
    User(name::AbstractString)
    User(duser::AbstractDict{<:AbstractString})

User model pairing an `NT` ledger record with its cached net `balance`.
"""
mutable struct User
    user::NT
    balance::Money

    User(user::NT) = new(user, calc_balance(user.owes, user.owed_by))
    User(name::AbstractString) = User(NT(name))

    function User(duser::AbstractDict{<:AbstractString})
        owes_dict = DSF(String(k) => Money(v) for (k, v) ∈ get(duser, "owes", DSF()))
        owed_by_dict = DSF(String(k) => Money(v) for (k, v) ∈ get(duser, "owed_by", DSF()))
        User(NT(duser["name"]; owes = owes_dict, owed_by = owed_by_dict))
    end
end

name(u::User) = u.user.name
owes(u::User) = u.user.owes
owed_by(u::User) = u.user.owed_by

"""
    update!(; borrower::User, lender::User, amt::Money)

Record a loan of `amt` from `lender` to `borrower`, netting out any reciprocal
debt, clearing near-zero entries, and recomputing both users' balances.
"""
function update!(; borrower::User, lender::User, amt::Money)
    attr_b = _update!(borrower, name(lender), amt, :owed_by)
    _post_update!(borrower, name(lender), attr_b)
    borrower.balance = calc_balance(owes(borrower), owed_by(borrower))

    attr_l = _update!(lender, name(borrower), amt, :owes)
    _post_update!(lender, name(borrower), attr_l)
    lender.balance = calc_balance(owes(lender), owed_by(lender))
    nothing
end

function ==(u₁::User, u₂::User)::Bool
    name(u₁) == name(u₂) &&
        owes(u₁) == owes(u₂) &&
        owed_by(u₁) == owed_by(u₂) &&
        u₁.balance ≈ u₂.balance
end

"""
    Users()
    Users(users::Vector{User})

In-memory collection of `User` records keyed under `:users`.
"""
struct Users
    coll::Dict{Symbol,Vector{User}}

    Users() = new(Dict{Symbol,Vector{User}}(:users => User[]))
    Users(users::Vector{User}) = new(Dict{Symbol,Vector{User}}(:users => users))
end

coll(users::Users) = users.coll[:users]

add_to_users!(users::Users, user::User) = push!(users.coll[:users], user)

## Default global user collection (kept for backward compatibility)
const YA_users = Ref{Users}(Users())

"""
    create_user([users::Users], name::AbstractString; owes=Dict(), owed_by=Dict())

Construct a new `User` and append it to `users` (defaulting to `YA_users[]`).
"""
function create_user(
    users::Users,
    name::AbstractString;
    owes::DSF = DSF(),
    owed_by::DSF = DSF(),
)::User
    user = User(NT(name; owes, owed_by))
    add_to_users!(users, user)
    user
end

create_user(name::AbstractString; owes::DSF = DSF(), owed_by::DSF = DSF())::User =
    create_user(YA_users[], name; owes, owed_by)

"""
    create_iou(borrower::User, lender::User, amt::Money)

Apply an IOU of `amt` between distinct `borrower` and `lender` users.
"""
function create_iou(borrower::User, lender::User, amt::Money)
    @assert name(borrower) ≠ name(lender)
    update!(; borrower, lender, amt)
end

calc_sum(iou::DSF)::Money = sum(values(iou); init = zero(Money))

"""
    calc_balance(owes::DSF, owed_by::DSF)

Compute net balance `sum(owed_by) - sum(owes)`, snapping values within
`ZERO_TOL` of zero to `0.0`.
"""
function calc_balance(owes::DSF, owed_by::DSF)::Money
    bal = calc_sum(owed_by) - calc_sum(owes)
    isapprox(bal, zero(Money); atol = ZERO_TOL) ? zero(Money) : bal
end

function stringify(user::User; attr::Symbol = :owes)
    entries =
        join(["$(uname): $(uamt)" for (uname, uamt) ∈ getfield(user.user, attr)], ", ")
    isempty(entries) ? "" : string("{ ", entries, " }")
end

function _update!(tuser::User, peer::String, amt::Money, attr::Symbol)::Symbol
    hsh = getfield(tuser.user, attr)
    val = get(hsh, peer, zero(Money))

    if val > zero(Money)
        hsh[peer] = val - amt
        attr
    else
        o_attr = attr === :owed_by ? :owes : :owed_by
        o_hsh = getfield(tuser.user, o_attr)
        o_hsh[peer] = get(o_hsh, peer, zero(Money)) + amt
        o_attr
    end
end

function _post_update!(tuser::User, peer::String, attr::Symbol)
    hsh₁ = getfield(tuser.user, attr)
    haskey(hsh₁, peer) || return nothing

    val = hsh₁[peer]
    if isapprox(val, zero(Money); atol = ZERO_TOL)
        delete!(hsh₁, peer)
    elseif val < zero(Money)
        o_attr = attr === :owed_by ? :owes : :owed_by
        hsh₂ = getfield(tuser.user, o_attr)
        hsh₂[peer] = -val
        delete!(hsh₁, peer)
    end
    nothing
end

end  ## module
