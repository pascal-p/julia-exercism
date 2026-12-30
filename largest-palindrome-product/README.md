## Project Euler: Problem 4: Largest palindrome product

A palindromic number reads the same both ways.
The largest palindrome made from the product of two 2-digit numbers is `9009 = 91 × 99`.

Find the largest palindrome made from the product of two `n`-digit numbers.

### Test

    lpp(2) should return a number.

    lpp(2) should return 9009.

    lpp(3) should return 906609.

## Lessons learned

- **Top-down palindrome construction + divisibility by 11:** The original nested product loop checked `string(cp)` on billions of candidates (`lpp(9)` took ~535 s and allocated 702 GiB). Generating `2n`-digit palindromes directly from largest down and testing only multiples of `11` (since every even-digit palindrome is divisible by `11`) behind a typed function barrier (`Int64` / `Int128` / `BigInt`) cut `lpp(9)` to **~3.5 s** with zero allocations in the hot loop.
- **Zero-allocation `ispalindrome`:** Replaced `string(n)` allocation with half-digit integer reversal (`while n > rev`), which is both faster and overflow-safe across fixed-width integer types (`Int8`, `UInt8`, `Int64`, etc.) while returning `false` for negative numbers.
- **Edge cases & input validation:** Handled `n = 1` in `lpp₂` (previously returned `nothing`), rejected `Bool` inputs (`true`/`false`), validated `0 < f ≤ 1` in `lpp₂`, promoted wider integer types to prevent `Int64` overflow for `n ≥ 10`, and fixed the `"stritcly"` typo in error messages.
- **Consolidated tests & docstrings:** Merged the `lpp₂` test cases from `runtests_alt.jl` into `runtests.jl`, archived `runtests_alt.jl`, and added 4-space indented docstring signatures to `lpp`, `lpp₂`, and `ispalindrome`.

## Version compatibility
This exercise has been tested on Julia versions >=1.0.
