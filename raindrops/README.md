# Raindrops

Your task is to convert a number into a string that contains raindrop sounds corresponding to certain potential factors. A factor is a number that evenly divides into another number, leaving no remainder. The simplest way to test if a one number is a factor of another is to use the [modulo operation](https://en.wikipedia.org/wiki/Modulo_operation).

The rules of `raindrops` are that if a given number:

- has 3 as a factor, add 'Pling' to the result.
- has 5 as a factor, add 'Plang' to the result.
- has 7 as a factor, add 'Plong' to the result.
- _does not_ have any of 3, 5, or 7 as a factor, the result should be the digits of the number.

## Examples

- 28 has 7 as a factor, but not 3 or 5, so the result would be "Plong".
- 30 has both 3 and 5 as factors, but not 7, so the result would be "PlingPlang".
- 34 is not factored by 3, 5, or 7, so the result would be "34".

## Source

A variation on FizzBuzz, a famous technical interview question that is intended to weed out potential candidates. That question is itself derived from Fizz Buzz, a popular children's game for teaching division. [https://en.wikipedia.org/wiki/Fizz_buzz](https://en.wikipedia.org/wiki/Fizz_buzz)

## Lessons learned

- **Zero & negative integer edge cases:** Removed the `num ≤ 1 && return string(num)` early exit, which returned `"0"` instead of `"PlingPlangPlong"` and skipped raindrop sounds for negative multiples (`-3`, `-5`, `-7`, `-15`, `-105`). Also removed the redundant `while num % f == 0; num ÷= f; end` loop that would loop infinitely on `0`.
- **`Bool <: Integer` guard:** Added `raindrops(::Bool)` dispatch to reject `true`/`false` with `ArgumentError` instead of treating them as integers.
- **Concrete tuple table & type stability:** Replaced `Dict{Integer, Symbol}` and sorted `Vector{Integer}` (whose abstract element type caused `num ∈ FACTORS` to infer `Union{Missing, Bool}` and heap-box entries) with `const SOUNDS = ((3, "Pling"), (5, "Plang"), (7, "Plong"))`.
- **Low-allocation formatting & idioms:** Streamed matching sounds into an `IOBuffer` using `∈`, `iszero(number % factor)`, `String(take!(io))`, and an implicit final return, while preserving generic `Integer` support (`Int8`, `UInt`, `BigInt`, `typemax(Int)`).
- **Docstrings:** Replaced the stale top-of-file `@code_warntype` block with a proper `"""..."""` docstring attached to `raindrops`.

## Interactive Notebook

Launch the Pluto notebook from inside `raindrops/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./raindrops_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
