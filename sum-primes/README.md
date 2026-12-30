# Sum Primes

Return the sum of all prime numbers less than or equal to a given integer `n`.

## Lessons learned

- **Handle non-positive and `≤ 1` boundaries:** Calling `Primes{T}(n)` for `n ≤ 0` threw `AssertionError`; added a short-circuit guard `n ≤ 1 && return zero(T)` to return `0` cleanly for negative numbers, `0`, and `1`.
- **Reject `Bool` explicitly:** Because `Bool <: Integer` in Julia, `sum_primes(true)` and `sum_primes(false)` previously matched the integer method instead of raising `ArgumentError`. Added `sum_primes(::Bool)` to throw `ArgumentError`.
- **Docstring placement:** Moved the docstring directly above `function sum_primes` with a 4-space indented signature (a string literal inside the function body is not registered as a docstring in Julia).
- **Robust `LOAD_PATH` handling:** Replaced the relative `"../primes/src"` path with an idempotent `joinpath(@__DIR__, "..", "primes", "src")` check so the file loads reliably from any working directory.
- **Concrete integer behavior & edge-case tests:** Verified `Int8`, `UInt8`, `Int32`, and `BigInt` inputs in `runtests.jl` (confirming `Base.sum` widens narrow integers without overflowing).

## Version compatibility

This exercise has been tested on Julia versions >=1.0.
