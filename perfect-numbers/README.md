# Perfect Numbers

Determine if a number is perfect, abundant, or deficient based on
Nicomachus' (60 - 120 CE) classification scheme for natural numbers.

The Greek mathematician [Nicomachus](https://en.wikipedia.org/wiki/Nicomachus) devised a classification scheme for natural numbers, identifying each as belonging uniquely to the categories of **perfect**, **abundant**, or **deficient** based on their [aliquot sum](https://en.wikipedia.org/wiki/Aliquot_sum). The aliquot sum is defined as the sum of the factors of a number not including the number itself. For example, the aliquot sum of 15 is (1 + 3 + 5) = 9

- **Perfect**: aliquot sum = number
  - 6 is a perfect number because (1 + 2 + 3) = 6
  - 28 is a perfect number because (1 + 2 + 4 + 7 + 14) = 28

- **Abundant**: aliquot sum > number
  - 12 is an abundant number because (1 + 2 + 3 + 4 + 6) = 16
  - 24 is an abundant number because (1 + 2 + 3 + 4 + 6 + 8 + 12) = 36

- **Deficient**: aliquot sum < number
  - 8 is a deficient number because (1 + 2 + 4) = 7
  - Prime numbers are deficient

Implement a way to determine whether a given number is **perfect**, **abundant** or **deficient**.

## Lessons learned

- **Aliquot sum of `1` & unifying the predicates:** The number `1` has no proper divisors, so `Σ_proper_divisors(1)` must return `0` (`isone(n) && return zero(widen(n))`), not `1`. Returning `1` made `isperfect(1)` erroneously return `true` (and even masked an operator-precedence bug in `runtests.jl` where `2^p-1 * (2^p - 1)` evaluated to `1`!). Note also the Julia gotcha: `n == one` compares `n` to the function `Base.one` (always `false`); use `isone(n)` or `n == one(n)`. Once `Σ_proper_divisors(1) == 0`, `isdeficient` needs no special case and folds cleanly into the `for (fun, op, rel)` `@eval` loop alongside `isperfect` and `isabundant`.
- **Exact integer bounds & overflow-free accumulation:** Replacing `while d * d ≤ n` with `for d in oftype(n, 2):isqrt(n)` avoids `d * d` overflow on large integers and keeps `d` in `typeof(n)` (unlike `2 * one(n)`, which promotes small types like `Int8` to `Int64`). Initializing the accumulator as `one(widen(n))` prevents overflow for abundant numbers whose aliquot sum exceeds `typemax(typeof(n))` (such as `Int8(120)` → `240`) while keeping the function type-stable (and omitting any abstract `::Integer` return-type annotation).
- **`DomainError` & `Bool <: Integer` dispatch:** Passing the offending value to `DomainError(n, msg)` preserves `err.val == n`, and adding a specialized `check_domain(b::Bool)` method rejects booleans (which are subtypes of `Integer` in Julia) cleanly via multiple dispatch.
- **Docstrings on generated functions:** Using `@doc $doc function $fun(...)` inside `@eval` attaches proper docstrings to all three generated predicates (`isperfect`, `isabundant`, `isdeficient`) instead of leaving floating string literals.

## Interactive Notebook
Launch the Pluto notebook from inside `perfect-numbers/`:
```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./perfect-numbers_pluto.jl")'
```

## Source

Taken from Chapter 2 of Functional Thinking by Neal Ford. [http://shop.oreilly.com/product/0636920029687.do](http://shop.oreilly.com/product/0636920029687.do)

## Version compatibility

This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
