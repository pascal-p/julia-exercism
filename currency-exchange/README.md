# Currency Exchange

## 1. Estimate value after exchange

Create the `exchange_money()` function, taking 2 parameters:

1. `budget` : The amount of money you are planning to exchange.
2. `exchange_rate` : The amount of domestic currency equal to one unit of foreign currency.

This function should return the value of the exchanged currency.

**Note:** If your currency is USD and you want to exchange USD for EUR with an exchange rate of `1.20`, then `1.20 USD == 1 EUR`.
```julia
julia> exchange_money(127.5, 1.2)
106.25
```

## 2. Calculate currency left after an exchange

Create the `get_change()` function, taking 2 parameters:

1. `budget` : Amount of money before exchange.
2. `exchanging_value` : Amount of money that is *taken* from the budget to be exchanged.

This function should return the amount of money that *is left* from the budget.

```julia
julia> get_change(127.5, 120)
7.5
```

## 3. Calculate value of bills

Create the `get_value_of_bills()` function, taking 2 parameters:

1. `denomination` : The value of a single bill.
2. `number_of_bills` : Amount of bills you received.

This exchanging booth only deals in cash of certain increments.
The total you receive must be divisible by the value of one "bill" or unit, which can leave behind a fraction or remainder.
Your function should return only the total value of the bills (_excluding fractional amounts_) the booth would give back.
Unfortunately, the booth gets to keep the remainder/change as an added bonus.

```julia
julia> get_value_of_bills(5, 128)
640
```

## 4. Calculate number of bills

Create the `get_number_of_bills()` function, taking `budget` and `denomination`.

This function should return the _number of new currency bills_ that you can receive within the given _budget_.
In other words:  How many _whole bills_ of new currency fit into the amount of old currency you have in your budget?
Remember -- you can only receive _whole bills_, not fractions of bills, so remember to divide accordingly.
Effectively, you are rounding _down_ to the nearest whole bill/denomination.

```julia
julia> get_number_of_bills(127.5, 5)
25
```

## 5. Calculate value after exchange

Create the `exchangeable_value()` function, taking `budget`, `exchange_rate`, `spread`, and `denomination`.

Parameter `spread` is the *percentage taken* as an exchange fee, written as an integer.
It needs to be converted to decimal by dividing it by 100.
If `1.00 EUR == 1.20 USD` and the *spread* is `10`, the actual exchange rate will be: `1.00 EUR == 1.32 USD` because 10% of 1.20 is 0.12, and this additional fee is added to the exchange.

This function should return the maximum value of the new currency after calculating the *exchange rate* plus the *spread*.
Remember that the currency *denomination* is a whole number, and cannot be sub-divided.

**Note:** Returned value should be `int` type.

```julia
julia> exchangeable_value(127.25, 1.20, 10, 20)
80
julia> exchangeable_value(127.25, 1.20, 10, 5)
95
```

## 6. Calculate non-exchangeable value

Create the `non_exchangeable_value()` function, taking `budget`, `exchange_rate`, `spread`, and `denomination`.

This function should return the value that is *not* exchangeable due to the *denomination* of the bills.
Remember - this booth gets to keep the change _in addition_ to charging an exchange fee.
Start by calculating the value you would receive if you were able to keep subdivided bills, then subtract the amount you would receive in whole bills.
Both amounts should take the spread, or the exchange fee into account.

**Note:** Returned value should be `int` type.

```julia
julia> non_exchangeable_value(127.25, 1.20, 10, 20)
16
julia> non_exchangeable_value(127.25, 1.20, 10, 5)
1
```
## Exception messages

Sometimes it is necessary to raise an exception. When you do this, you should include a meaningful error message to
indicate what the source of the error is. This makes your code more readable and helps significantly with debugging. Not
every exercise will require you to raise an exception, but for those that do, the tests will only pass if you include
a message.

To raise a message with an exception, just write it as an argument to the exception type. 
```julia
throw(ArgumentError("Meaningful message indicating the source of the error"))
```

## Lessons learned

- **Floor vs. round before denomination division:** `exch_value_helper` previously called `round(res; digits = 0)` instead of `floor(Int, res)`. When the fractional part was `≥ 0.5` near a denomination boundary (e.g., `99.8` with denomination `20`), `exchangeable_value` returned `100` (exceeding the budget) and `non_exchangeable_value` returned `-1`. Using `floor(Int, budget / exc_rate_spread)` preserves `exchangeable_value + non_exchangeable_value == whole` and `0 ≤ non_exchangeable_value < denomination`.
- **Missing `get_number_of_bills`:** Implemented the missing `get_number_of_bills(budget, denomination)` function specified in section 4 using `floor(Int, budget / denomination)` with input guards.
- **Concrete `Decimal` & type stability:** Replaced abstract `x::Real` in `Decimal` with concrete `x::Float64`, dropped the abstract `ExcVal` (`NamedTuple{(:raw, :exc),Tuple{Real,Integer}}`) return annotation, and used `(; whole, exc)` shorthand so `exch_value_helper` returns a concrete named tuple.
- **Removed redundant `Unsigned` → `Signed` round-trip:** `get_value_of_bills`, `exchangeable_value`, and `non_exchangeable_value` converted `Integer` arguments through `Unsigned(...)` and back to `::Signed`, causing `MethodError` on `BigInt` and potential wrapping/conversion errors on small unsigned types. Accepting `Integer` directly with non-negative / positive guards fixes both.
- **Input validation & `Bool` guards:** Added guards for `budget < 0`, `exchange_rate ≤ 0`, `denomination ≤ 0`, `exchanging_value < 0`, and `Bool <: Integer <: Real` across all public functions, throwing `ArgumentError` with descriptive messages.
- **Idiomatic Julia & docstrings:** Removed the redundant `f = 100.0` multiply/divide in `exchange_money`, simplified `Base.show` with `isinteger(d.x)` and ternary syntax, used short-form `exchangeable_value`, and updated docstrings to match the actual signatures and behavior.

## Running the tests

To run the tests, run `julia runtests.jl`

