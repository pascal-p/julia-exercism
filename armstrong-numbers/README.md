# Armstrong Numbers

An [Armstrong number](https://en.wikipedia.org/wiki/Narcissistic_number) is a number that is the sum of its own digits each raised to the power of the number of digits.

For example:

- 9 is an Armstrong number, because `9 = 9^1 = 9`
- 10 is *not* an Armstrong number, because `10 != 1^2 + 0^2 = 1`
- 153 is an Armstrong number, because: `153 = 1^3 + 5^3 + 3^3 = 1 + 125 + 27 = 153`
- 154 is *not* an Armstrong number, because: `154 != 1^3 + 5^3 + 4^3 = 1 + 125 + 64 = 190`

Write some code to determine whether a number is an Armstrong number.

## Source

Wikipedia [https://en.wikipedia.org/wiki/Narcissistic_number](https://en.wikipedia.org/wiki/Narcissistic_number)

## Lessons learned

- **Silent `UInt128` overflow at 39 digits:** The original `POW_LIM = 40` allowed 39-digit numbers to accumulate in `UInt128`, but `39 * BigInt(9)^39 = 640504927462165667703027244227660956271 > typemax(UInt128)`. Tightened the threshold to `MAX_U128_DIGITS = 38` (`38 * 9^38 ≤ typemax(UInt128)`) and switched to `BigInt` with early exit (`acc > n && return false`) for `d ≥ 39`.
- **Zero-allocation digit extraction:** Replaced `string(n)`, `collect`, and `map` allocations with `ndigits(n)` and `divrem(rem, 10)` inside a type-stable helper `_isarmstrong_sum(n, d, T)`, achieving 0 heap allocations for fixed-width integers.
- **Explicit edge-case handling:** Added `n < 0 && return false` (previously crashed with `ArgumentError` parsing `'-'`), guarded `isarmstrong(::Bool)` with `ArgumentError` (`Bool <: Integer`), and added tests for `0`, negative integers, `Int8`/`UInt*`/`Int128`/`BigInt`, `typemax`, and 39-digit overflow boundaries.
- **Docstring & style:** Placed a `"""..."""` docstring with a 4-space indented signature directly above `isarmstrong`, using `∈`, `≤`, short-circuit guards, and implicit final returns.

## Interactive Notebook

Launch the Pluto notebook from inside `armstrong-numbers/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./armstrong-numbers_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
