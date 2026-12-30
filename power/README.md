# Power

Write a program to compute `xᵇ`, where `x` and `b` are both integers, `b ≥ 0`.

1. Implement the standard method (repetition of multiplication).
2. Implement a fast version using squaring, multiplication, and division by 2 (recursively).
3. Implement a fast version using squaring, multiplication, and division by 2 (iteratively).

Track the number of basic operations (here multiplications).

## Lessons learned

- **Iterative `fast_power` bug on odd exponents:** The original iterative implementation decremented `b` when odd and multiplied `r *= y` before setting `x = r`, which squared `y` on subsequent iterations and produced wrong answers such as `fast_power(2, 11) == 8192` instead of `2048`. Rewriting it as standard binary exponentiation (`while exp > 0`) fixes every exponent and tracks the minimal multiplication count (`(2048, 5)` for `2^11`, `(2^128, 7)` for `BigInt(2)^128`).
- **Exact integer division & accurate multiplication counts:** Replaced `floor(Int, b / 2)` in `fast_power_rec` with exact integer division `exp ÷ 2` so large `BigInt` exponents never lose precision or throw `InexactError`. Fixed the `b == 2` base case multiplication count from `0` to `1` and counted the odd-step multiplication `val * p` in `fast_power_rec`.
- **Replaced brittle `@base_power` macro and abstract `TInt`:** Removed the AST-slicing `@base_power` macro and non-`const` `TInt = Tuple{Integer,Integer}` alias in favor of a plain `_power_base_case(x::T, b::Integer)` helper that preserves the input type (`one(T)`, `zero(T)`), rejects `Bool` arguments, and fixes the `"undertermined form"` typo.
- **Idiomatic Julia & docstrings:** Used `∈` iteration, Unicode `≤`/`≥`/`÷`, `isodd`, implicit final returns, short-circuit guards, and 4-space indented docstring signatures.

## Version compatibility
This exercise has been tested on Julia versions >=1.0.
