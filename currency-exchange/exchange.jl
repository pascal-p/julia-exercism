using Printf

"""
    Decimal(x::Real)

A fixed two-decimal-place currency wrapper storing `x` rounded to 2 digits as `Float64`.
"""
struct Decimal <: Real
    x::Float64
    Decimal(x::Real) = new(round(Float64(x); digits = 2))
end

Base.show(io::IO, d::Decimal) =
    isinteger(d.x) ? print(io, @sprintf("%d", d.x)) : print(io, @sprintf("%.2f", d.x))

"""
    exchange_money(budget::Real, exchange_rate::Real)

Compute the value of the exchanged currency as a [`Decimal`](@ref).

# Examples
```julia-repl
julia> exchange_money(127.5, 1.2)
106.25
```
"""
function exchange_money(budget::Real, exchange_rate::Real)
    (budget isa Bool || exchange_rate isa Bool) &&
        throw(ArgumentError("Expecting non-boolean numbers as input to `exchange_money`"))
    budget < 0 && throw(ArgumentError("Expecting budget ≥ 0, got $(budget)"))
    exchange_rate ≤ 0 &&
        throw(ArgumentError("Expecting exchange_rate > 0, got $(exchange_rate)"))
    Decimal(budget / exchange_rate)
end

exchange_money(::Any, ::Any) =
    throw(ArgumentError("Expecting numbers as input to `exchange_money`"))


"""
    get_change(budget::Real, exchanging_value::Real)

Compute the amount of money that is left from `budget` as a [`Decimal`](@ref).

# Examples
```julia-repl
julia> get_change(127.5, 120)
7.5
```
"""
function get_change(budget::Real, exchanging_value::Real)
    (budget isa Bool || exchanging_value isa Bool) &&
        throw(ArgumentError("Expecting non-boolean numbers as input to `get_change`"))
    budget < 0 && throw(ArgumentError("Expecting budget ≥ 0, got $(budget)"))
    exchanging_value < 0 &&
        throw(ArgumentError("Expecting exchanging_value ≥ 0, got $(exchanging_value)"))
    exchanging_value > budget && throw(
        ArgumentError(
            "Expecting exchanging_value(= $(exchanging_value)) ≤ budget(= $(budget))",
        ),
    )
    Decimal(budget - exchanging_value)
end

get_change(::Any, ::Any) =
    throw(ArgumentError("Expecting numbers as input to `get_change`"))

"""
    get_value_of_bills(denomination::Integer, number_of_bills::Integer)

Return the total value of the bills (excluding fractional amounts).

# Examples
```julia-repl
julia> get_value_of_bills(5, 128)
640
```
"""
function get_value_of_bills(denomination::Integer, number_of_bills::Integer)
    (denomination isa Bool || number_of_bills isa Bool) && throw(
        ArgumentError("Expecting non-boolean integers as input to `get_value_of_bills`"),
    )
    (denomination < 0 || number_of_bills < 0) &&
        throw(ArgumentError("Expecting natural integer (zero included)"))
    denomination * number_of_bills
end

get_value_of_bills(::Any, ::Any) = throw(
    ArgumentError("Expecting numbers(natural integers) as input to `get_value_of_bills`"),
)

"""
    get_number_of_bills(budget::Real, denomination::Integer)

Return the number of whole bills of `denomination` that fit into `budget`.

# Examples
```julia-repl
julia> get_number_of_bills(127.5, 5)
25
```
"""
function get_number_of_bills(budget::Real, denomination::Integer)
    (budget isa Bool || denomination isa Bool) && throw(
        ArgumentError("Expecting non-boolean numbers as input to `get_number_of_bills`"),
    )
    budget < 0 && throw(ArgumentError("Expecting budget ≥ 0, got $(budget)"))
    denomination ≤ 0 &&
        throw(ArgumentError("Expecting denomination > 0, got $(denomination)"))
    floor(Int, budget / denomination)
end

get_number_of_bills(::Any, ::Any) =
    throw(ArgumentError("Expecting numbers as input to `get_number_of_bills`"))


"""
    exchangeable_value(budget::Real, exchange_rate::Real, spread::Integer, denomination::Integer)

Return the maximum value of the new currency after applying `spread` (percentage)
and rounding down to a multiple of `denomination`.

# Examples
```julia-repl
julia> exchangeable_value(127.25, 1.20, 10, 20)
80
julia> exchangeable_value(127.25, 1.20, 10, 5)
95
```
"""
exchangeable_value(
    budget::Real,
    exchange_rate::Real,
    spread::Integer,
    denomination::Integer,
) = exch_value_helper(budget, exchange_rate, spread, denomination).exc

exchangeable_value(::Any, ::Any, ::Any, ::Any) =
    throw(ArgumentError("Expecting numbers as input to `exchangeable_value`"))

"""
    non_exchangeable_value(budget::Real, exchange_rate::Real, spread::Integer, denomination::Integer)

Return the whole-unit value that is *not* exchangeable due to the `denomination` of the bills.

# Examples
```julia-repl
julia> non_exchangeable_value(127.25, 1.20, 10, 20)
16
julia> non_exchangeable_value(127.25, 1.20, 10, 5)
1
```
"""
function non_exchangeable_value(
    budget::Real,
    exchange_rate::Real,
    spread::Integer,
    denomination::Integer,
)
    whole, exc_val = exch_value_helper(budget, exchange_rate, spread, denomination)
    whole - exc_val
end

non_exchangeable_value(::Any, ::Any, ::Any, ::Any) =
    throw(ArgumentError("Expecting numbers as input to `non_exchangeable_value`"))

## Internal helpers

function exch_value_helper(
    budget::Real,
    exchange_rate::Real,
    spread::Integer,
    denomination::Integer,
)
    (
        budget isa Bool ||
        exchange_rate isa Bool ||
        spread isa Bool ||
        denomination isa Bool
    ) && throw(ArgumentError("Expecting non-boolean numbers as input"))
    budget < 0 && throw(ArgumentError("Expecting budget ≥ 0, got $(budget)"))
    exchange_rate ≤ 0 &&
        throw(ArgumentError("Expecting exchange_rate > 0, got $(exchange_rate)"))
    spread < 0 && throw(ArgumentError("Expecting spread ≥ 0, got $(spread)"))
    denomination ≤ 0 &&
        throw(ArgumentError("Expecting denomination > 0, got $(denomination)"))
    exc_rate_spread = exchange_rate * (1 + spread / 100)
    whole = floor(Int, budget / exc_rate_spread)
    exc = (whole ÷ denomination) * denomination
    (; whole, exc)
end
