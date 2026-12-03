# Rational Numbers

A rational number is defined as the quotient of two integers `a` and `b`, called the numerator and denominator, respectively, where `b != 0`.

The absolute value `|r|` of the rational number `r = a/b` is equal to `|a|/|b|`.

The sum of two rational numbers `r1 = a1/b1` and `r2 = a2/b2` is `r1 + r2 = a1/b1 + a2/b2 = (a1 * b2 + a2 * b1) / (b1 * b2)`.

The difference of two rational numbers `r1 = a1/b1` and `r2 = a2/b2` is `r1 - r2 = a1/b1 - a2/b2 = (a1 * b2 - a2 * b1) / (b1 * b2)`.

The product (multiplication) of two rational numbers `r1 = a1/b1` and `r2 = a2/b2` is `r1 * r2 = (a1 * a2) / (b1 * b2)`.

Dividing a rational number `r1 = a1/b1` by another `r2 = a2/b2` is `r1 / r2 = (a1 * b2) / (a2 * b1)` if `a2 * b1` is not zero.

Exponentiation of a rational number `r = a/b` to a non-negative integer power `n` is `r^n = (a^n)/(b^n)`.

Exponentiation of a rational number `r = a/b` to a negative integer power `n` is `r^n = (b^m)/(a^m)`, where `m = |n|`.

Exponentiation of a rational number `r = a/b` to a real (floating-point) number `x` is the quotient `(a^x)/(b^x)`, which is a real number.

Exponentiation of a real number `x` to a rational number `r = a/b` is `x^(a/b) = root(x^a, b)`, where `root(p, q)` is the `q`th root of `p`.

Implement the following operations:
 - addition, subtraction, multiplication and division of two rational numbers,
 - absolute value, exponentiation of a given rational number to an integer power, exponentiation of a given rational number to a real (floating-point) power, exponentiation of a real number to a rational number.

Your implementation of rational numbers should always be reduced to lowest terms. For example, `4/4` should reduce to `1/1`, `30/60` should reduce to `1/2`, `12/8` should reduce to `3/2`, etc. To reduce a rational number `r = a/b`, divide `a` and `b` by the greatest common divisor (gcd) of `a` and `b`. So, for example, `gcd(12, 8) = 4`, so `r = 12/8` can be reduced to `(12/4)/(8/4) = 3/2`.

Assume that the programming language you are using does not have an implementation of rational numbers.

## Lessons learned

- **Hardware overflow checking (`Base.Checked` + `widen`):** Replaced ~90 lines of manual sign-checking overflow heuristics (`op_checked`, `sub_checked`, `_retry`) with `Base.Checked.{add,sub,mul}_with_overflow` + `widen`. Manual sign checks had missed `typemin(Int) * typemax(Int)` (whose wrapped `Int64` result is still negative), and also missed overflow in `/` and `<, ≤, >, ≥, ≠`.
- **Negative runtime powers vs. `Base.literal_pow`:** Literal `r^(-3)` appeared to work because Julia lowers literal negative powers to `inv(r)^3`, hiding a `DomainError` when the exponent is a runtime variable `n = -3`. Using `m = x isa Base.BitSigned ? unsigned(-x) : -x` handles all negative powers (including `typemin`) cleanly.
- **Avoiding type piracy & extending `Base` properly:**
  - Removed `//(n::Integer, d::Integer)` (which hijacked Julia's built-in `Base.Rational` globally) and introduced the non-`Base` Unicode operator `⊘` (`\oslash`).
  - Explicitly imported `Base: numerator, denominator` instead of shadowing them (and dropped redundant `Integer` methods).
- **Type preservation & `promote` / `convert`:**
  - Replaced `Base.one(Integer)` / hardcoded `0, 1` in `RationalNumber(x)`, `zero`, and `one` with `one(x)`, `zero(T)`, and `one(T)`.
  - Replaced the `@eval` `STYPES` constructor loop (which missed non-adjacent pairs like `(Int8, Int32)`) with `RationalNumber(x::Integer, y::Integer) = RationalNumber(promote(x, y)...)`.
  - Added `RationalNumber{T}(x::Integer)`, `RationalNumber{T}(r::RationalNumber)`, and `Base.convert(::Type{F}, r::RationalNumber) where {F<:AbstractFloat}` so `Base` handles mixed-type division and float equality (`RationalNumber(1, 2) == 0.5`) automatically.
- **No abstract return-type annotations & proper macro hygiene:** Dropped abstract return annotations (`::Integer`, `::YaReal`, `::RationalNumber`, `::Signed`), moved docstrings above `function` definitions, fixed `Base.abs` (`x ∈ SIGNED_INT_LE64` value-vs-type bug), and updated `@check_undefined_form` in `ya-macros.jl` to unwrap `:where` / `:(::)` AST nodes and interpolate `$r` / `$x` with `esc(fn)`.

## Interactive Notebook

Launch the Pluto notebook from inside `rational-numbers/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./rational-numbers_pluto.jl")'
```

## Source
Wikipedia [https://en.wikipedia.org/wiki/Rational_number](https://en.wikipedia.org/wiki/Rational_number)

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
