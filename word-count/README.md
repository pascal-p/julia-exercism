# Word Count

Given a phrase, count the occurrences of each _word_ in that phrase.

For the purposes of this exercise you can expect that a _word_ will always be one of:

1. A _number_ composed of one or more ASCII digits (ie "0" or "1234") OR
2. A _simple word_ composed of one or more ASCII letters (ie "a" or "they") OR
3. A _contraction_ of two _simple words_ joined by a single apostrophe (ie "it's" or "they're")

When counting words you can assume the following rules:

1. The count is _case insensitive_ (ie "You", "you", and "YOU" are 3 uses of the same word)
2. The count is _unordered_; the tests will ignore how words and counts are ordered
3. Other than the apostrophe in a _contraction_ all forms of _punctuation_ are ignored
4. The words can be separated by _any_ form of whitespace (ie "\t", "\n", " ")

For example, for the phrase `"That's the password: 'PASSWORD 123'!", cried the Special Agent.\nSo I fled.` the count would be:

```text
that's: 1
the: 2
password: 2
123: 1
cried: 1
special: 1
agent: 1
so: 1
i: 1
fled: 1
```

## Source

This is a classic toy problem, but we were reminded of it by seeing it in the Go Tour.

## Lessons learned

- **Tokenizing with `eachmatch` instead of `split` + `strip`:** The original `split(sentence, r"\t|\n|\s|,|_")` pipeline missed punctuation separators like `;`, `/`, `-`, and `(`, left stray quotes on tokens like `('large')` and `'PASSWORD 123'!`, and accepted repeated apostrophes like `"it''s"`. Matching words directly with `const WORD_RE = r"[a-z0-9]+(?:'[a-z0-9]+)*"i` handles all separators, quoted words, numbers, and contractions in one pass.
- **Concrete container types:** Replaced `Dict{AbstractString,Int}` (abstract key type) with concrete `Dict{String,Int}` across all inputs including `SubString` and empty strings.
- **Docstring placement & dead code:** Moved the docstring *above* `function wordcount` with a 4-space indented signature (previously inside the body, where Julia ignores it) and removed the superseded `wordcount_v1` and `Punctuation` array.
- **Idiomatic Julia style:** Used `∈` for iteration, `get(counts, w, 0) + 1`, generic `AbstractString` input signature, and an implicit final return.

## Interactive Notebook

Launch the Pluto notebook from inside `word-count/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./word-count_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
