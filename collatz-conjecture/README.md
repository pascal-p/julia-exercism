# Collatz Conjecture

The Collatz Conjecture or 3x+1 problem can be summarized as follows:

Take any positive integer n. If n is even, divide n by 2 to get n / 2. If n is
odd, multiply n by 3 and add 1 to get 3n + 1. Repeat the process indefinitely.
The conjecture states that no matter which number you start with, you will
always reach 1 eventually.

Given a number n, return the number of steps required to reach 1.

## Examples

Starting with n = 12, the steps would be as follows:

0. 12
1. 6
2. 3
3. 10
4. 5
5. 16
6. 8
7. 4
8. 2
9. 1

Resulting in 9 steps. So for input n = 12, the return value would be 9.

## Source

An unsolved problem in mathematics named after mathematician Lothar Collatz [https://en.wikipedia.org/wiki/3x_%2B_1_problem](https://en.wikipedia.org/wiki/3x_%2B_1_problem)

## Lessons learned

- **Concrete return type & zero allocations:** Removed the abstract `::Unsigned` return annotation and `n_step::Unsigned = 0` boxing so `collatz_steps` returns a concrete, fully inferred `Int` with `0` allocations for fixed-width integers.
- **Overflow protection & `BigInt` dispatch:** Kept `UInt128` widening so small types (`Int8`, `Int16`, `UInt64`, `Int64`) never overflow on `3n + 1`, and added checked arithmetic (`Base.checked_mul` / `Base.checked_add`) via `_next_collatz` so `typemax(Int128)` / `typemax(UInt128)` throw `OverflowError` instead of silently wrapping, while `BigInt` handles arbitrary-precision trajectories.
- **Exact bit shift & `Bool` guard:** Replaced `n ÷ 2` with `n >> 1` for positive integers, fixed `DomainError(n, "n must be > 0")` to carry the offending value `n` in `err.val`, and added `collatz_steps(::Bool)` dispatch to reject `Bool <: Integer` with `ArgumentError`.
- **Idiomatic style & docstring:** Added a `"""..."""` docstring above `collatz_steps`, switched to short-circuit guards (`n > 0 || throw(...)`) and implicit final returns, and used `∈` in `runtests.jl`.

## Interactive Notebook

Launch the Pluto notebook from inside `collatz-conjecture/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./collatz-conjecture_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
