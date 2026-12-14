# Acronym

Convert a phrase to its acronym.

Techies love their TLA (Three Letter Acronyms)!

Help generate some jargon by writing a program that converts a long name
like Portable Network Graphics to its acronym (PNG).

## Lessons learned

- **Matching words directly vs. splitting on a punctuation blacklist:** Splitting on `r"[\s,\.:;\-_\"]"` and indexing `'A' ≤ w[1] ≤ 'Z' ? w[1] : w[2]` crashed with `BoundsError` on standalone punctuation (`"Hello ! World"`, `" ! - ? "`), grabbed `'('` on repeated punctuation (`"((Hello)) World"`), and threw `StringIndexError` on multi-byte UTF-8 letters (`"École"`). Matching Unicode words directly with `const WORD_RE = r"\p{L}+(?:'\p{L}+)*"` via `eachmatch` keeps internal apostrophes (`"Halley's"`, `"Isn't"`) inside a single word, skips all other punctuation, handles full Unicode safely, and only uppercases `first(m.match)` instead of the entire word.
- **Operator precedence (`|>` vs. `->`):** Because `|>` binds tighter than `->`, writing `eachmatch(...) .|> m -> uppercase(first(m.match)) |> join` applies `join` *inside* the lambda to each single `Char`! Wrapping the lambda in parentheses (`(m -> ...)`) — or better yet, piping a lazy generator `(uppercase(first(m.match)) for m ∈ eachmatch(WORD_RE, phrase)) |> join` — avoids the precedence trap and eliminates intermediate vector allocations.
- **Keyword API forwarding to positional singleton dispatch:** Julia's multiple dispatch operates only on positional arguments (never keyword arguments). Exposing `acronym(phrase::AbstractString; style::Style = Lazy()) = acronym(phrase, style)` and dispatching on positional singleton types `::Lazy` and `::Eager` gives both a clean keyword API and zero-overhead compile-time dispatch, verified across both strategies with a parameterized `@testset ... for style ∈ (Lazy(), Eager())`.
- **Concrete return type:** Omitting the abstract `::AbstractString` return-type annotation preserves the concrete `String` return type from `join`.

## Interactive Notebook
Launch the Pluto notebook from inside `acronym/`:
```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./acronym_pluto.jl")'
```

## Source
Julien Vanier [https://github.com/monkbroc](https://github.com/monkbroc)


## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
