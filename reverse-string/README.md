# Reverse String

Reverse a string

For example:
input: "cool"
output: "looc"

## Bonus

Preserve grapheme clusters, i.e.

```julia
myreverse("hi 👋🏾") == "👋🏾 ih"
myreverse("as⃝df̅") == "f̅ds⃝a"
```

You will probably find the `Unicode` stdlib useful for this bonus task.

To enable the graphemes test, add `const TEST_GRAPHEMES = true` to the global scope of your file.

## Source

Introductory challenge to reverse an input string [https://medium.freecodecamp.org/how-to-reverse-a-string-in-javascript-in-3-different-ways-75e4763c68cb](https://medium.freecodecamp.org/how-to-reverse-a-string-in-javascript-in-3-different-ways-75e4763c68cb)

## Lessons learned

- **Matching the Exercism API & bonus flag:** Renamed `yareverse` to `myreverse` to match the exercise specification, moved `const TEST_GRAPHEMES = true` into `reverse-string.jl`, and preserved grapheme clusters by default without requiring a keyword flag.
- **Grapheme-aware reversal in O(n) time:** Replaced repeated `rstr = string(gr, rstr)` concatenation inside a loop (O(n²) time and allocations) with the idiomatic `using Unicode: graphemes` one-liner `myreverse(str::AbstractString) = join(reverse!(collect(graphemes(str))))`, keeping combining diacritics, skin-tone modifiers, ZWJ emoji sequences, and regional indicator flags intact.
- **Generic `AbstractString` input & concrete `String` output:** Widened the signature from `::String` to `::AbstractString` so `SubString` and `Test.GenericString` work seamlessly while `join` always returns a concrete `String`.
- **Edge-case coverage & documentation:** Added tests for empty/single-character strings, multi-byte UTF-8, `SubString`, `Test.GenericString`, combining marks (`"e\u0301a"`), ZWJ sequences, regional flags, and double reversal, and added a docstring above `myreverse`.

## Interactive Notebook

Launch the Pluto notebook from inside `reverse-string/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./reverse-string_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
