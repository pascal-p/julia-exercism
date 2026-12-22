# Pangram

Determine if a sentence is a pangram. A pangram (Greek: παν γράμμα, pan gramma,
"every letter") is a sentence using every letter of the alphabet at least once.
The best known English pangram is:
> The quick brown fox jumps over the lazy dog.

The alphabet used consists of ASCII letters `a` to `z`, inclusive, and is case
insensitive.

## Source

Wikipedia [https://en.wikipedia.org/wiki/Pangram](https://en.wikipedia.org/wiki/Pangram)

## Lessons learned

- **Return contract & off-by-one guard:** Fixed `ispangram` to return `Bool` instead of `(Bool, Dict{Char,Int})`, and removed the buggy `length(input) ≤ 26 && return false` check that rejected exact 26-letter pangrams such as `"abcdefghijklmnopqrstuvwxyz"`.
- **Zero-allocation `UInt32` bitmask & early exit:** Replaced `Dict{Char,Int}()` and `lowercase(input)` allocations with a single `UInt32` bitmask over ASCII `'a':'z'` / `'A':'Z'`, returning `true` immediately when `mask == ALL_ASCII_LETTERS` (`(UInt32(1) << 26) - UInt32(1)`).
- **Unicode safety without `lowercase`:** Checking ASCII ranges directly avoids `lowercase('İ')` folding to `"i\u0307"` (which would falsely count `'İ'` as `'i'`), and ensures non-ASCII letters (`'é'`, `'ß'`, `'İ'`, `'ſ'`, `'ü'`, `'ö'`) are ignored.
- **Generic signature & attached docstring:** Widened `input::String` to `input::AbstractString` (accepting `SubString` and other string views) and moved `const ALL_ASCII_LETTERS` above the docstring so `"""..."""` attaches cleanly to `ispangram`.

## Interactive Notebook

Launch the Pluto notebook from inside `pangram/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./pangram_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
