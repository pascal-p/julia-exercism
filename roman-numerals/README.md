# Roman Numerals

Write a function to convert from normal numbers to Roman Numerals.

The Romans were a clever bunch. They conquered most of Europe and ruled
it for hundreds of years. They invented concrete and straight roads and
even bikinis. One thing they never discovered though was the number
zero. This made writing and dating extensive histories of their exploits
slightly more challenging, but the system of numbers they came up with
is still in use today. For example the BBC uses Roman numerals to date
their programmes.

The Romans wrote numbers using letters - I, V, X, L, C, D, M. (notice
these letters have lots of straight lines and are hence easy to hack
into stone tablets).

```text
 1  => I
10  => X
 7  => VII
```

Standard Roman numerals cover integers from `1` up to `3999` (`MMMCMXCIX`).
(The Romans themselves didn't tend to go any higher)

Wikipedia says: Modern Roman numerals ... are written by expressing each
digit separately starting with the left most digit and skipping any
digit with a value of zero.

To see this in practice, consider the example of 1990.

In Roman numerals 1990 is MCMXC:

1000=M
900=CM
90=XC

2008 is written as MMVIII:

2000=MM
8=VIII

See also: http://www.novaroma.org/via_romana/numbers.html

## Lessons learned
- **Typing Against Float Infinite Loops & `Bool <: Integer`:** Leaving `to_roman(number)` untyped allowed `to_roman(1.5)` to loop forever (`divrem(0.5, 0) == (Inf, NaN)` and `NaN == 0` is always `false`). Constraining `to_roman(number::Integer)` rejects floats with `MethodError`, and `to_roman(_::Bool)` rejects booleans with `ArgumentError`.
- **Data Over Branches (13-Pair `NTuple`):** Including all six subtractive pairs (`CM`, `CD`, `XC`, `XL`, `IX`, `IV`) in a top-level immutable `NTuple{13,Tuple{Int,String}}` eliminates the per-call `Dict`, the `Core.Box`-capturing closure `roman_helper`, and all special-case `if`/`elseif` branches, while supporting the full standard range `1:3999`.
- **Zero-Temp-String `IOBuffer` Writes:** Using `for _ in 1:q; write(roman, sym); end` with `divrem(number, val)` and `String(take!(roman))` avoids allocating temporary strings from `sym ^ q` (even when `q == 0`) or repeated `string(roman, ...)` concatenation.

## Interactive Notebook
Launch the Pluto notebook from inside `roman-numerals/`:
```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./roman-numerals_pluto.jl")'
```

## Source

The Roman Numeral Kata [http://codingdojo.org/cgi-bin/index.pl?KataRomanNumerals](http://codingdojo.org/cgi-bin/index.pl?KataRomanNumerals)

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.

