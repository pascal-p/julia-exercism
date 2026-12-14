# Isogram

Determine if a word or phrase is an isogram.

An isogram (also known as a "nonpattern word") is a word or phrase without a repeating letter, however spaces and hyphens are allowed to appear multiple times.

Examples of isograms:

- lumberjacks
- background
- downstream
- six-year-old

The word *isograms*, however, is not an isogram, because the s repeats.

## Lessons learned

- **Whitelist with `isletter` instead of blacklisting with regex:** Replacing `occursin(NON_CHAR_REGEXP, string(ch))` — which allocated a `String` per character and missed non-letters like em-dashes (`—`), parentheses (`(`), digits (`2`), and symbols (`&`) — with `Base.isletter` handles full Unicode letters in $O(1)$ with zero allocations.
- **Lazy filtering & short-circuiting `allunique`:** Replacing the manual `Dict{AbstractChar,Integer}()` (abstract key/value types!) and eager `filter(isletter, str)` (which allocates a full filtered copy before checking) with `Iterators.filter(isletter, s)` + `allunique(lowercase, ...)` checks uniqueness lazily and short-circuits on the very first duplicate (and returns `true` for empty strings without a special guard).
- **Zero-cost currying in `|>` pipelines with `Base.Fix1`:** Unlike `Base.filter(f)`, neither `Iterators.filter` nor `allunique` provides a 1-arg curried form (`allunique(lowercase)` treats `lowercase` as the collection!). Wrapping 2-arg functions in `Base.Fix1` enables clean, zero-overhead pipelines:
  ```julia
  isisogram(s::AbstractString) =
      s |> Base.Fix1(Iterators.filter, isletter) |> Base.Fix1(allunique, lowercase)
  ```
- **Proper docstring placement:** Moved the misplaced `"Support unicode string"` string literal out of the function body into a triple-quoted docstring with a 4-space indented signature above `isisogram`.

## Interactive Notebook
Launch the Pluto notebook from inside `isogram/`:
```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./isogram_pluto.jl")'
```

## Source
Wikipedia [https://en.wikipedia.org/wiki/Isogram](https://en.wikipedia.org/wiki/Isogram)

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
