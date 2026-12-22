# Run Length Encoding

Implement run-length encoding and decoding.

Run-length encoding (RLE) is a simple form of data compression, where runs
(consecutive data elements) are replaced by just one data value and count.

For example we can represent the original 53 characters with only 13.

```text
"WWWWWWWWWWWWBWWWWWWWWWWWWBBBWWWWWWWWWWWWWWWWWWWWWWWWB"  ->  "12WB12W3B24WB"
```

RLE allows the original data to be perfectly reconstructed from
the compressed data, which makes it a lossless data compression.

```text
"AABCCCDEEEE"  ->  "2AB3CD4E"  ->  "AABCCCDEEEE"
```

For simplicity, you can assume that the unencoded string will only contain
the letters A through Z (either lower or upper case) and whitespace. This way
data to be encoded will never contain any numbers and numbers inside data to
be decoded always represent the count for the following character.

## Source

Wikipedia [https://en.wikipedia.org/wiki/Run-length_encoding](https://en.wikipedia.org/wiki/Run-length_encoding)

## Lessons learned

- **Generic `AbstractString` & safe iteration:** Widened `encode`/`decode` from `String` to `AbstractString` (so `SubString` views work without copying) and replaced `str[1]` / `str[2:end]` / `str[end]` indexing with `Iterators.peel` and single-pass `for cch ∈ str` iteration to avoid `StringIndexError` on multi-byte UTF-8 input.
- **Exact ASCII validation:** Replaced `lowercase(ch)` range checks with `'A' ≤ ch ≤ 'Z' || 'a' ≤ ch ≤ 'z' || ch == ' '` (`AbstractChar`) so Unicode case-folding quirks like Kelvin sign `'K'` are properly rejected with `ArgumentError`.
- **Single-pass O(n) `IOBuffer` encoding/decoding:** Replaced repeated `string(...)` concatenation and `cch ^ num` / `parse(Int, snum)` allocations with `IOBuffer` + `String(take!(io))` and direct digit accumulation using `Base.checked_mul` / `Base.checked_add` (throwing `OverflowError` on counts exceeding `typemax(Int)`).
- **Trailing count validation & docstrings:** Replaced the pre-loop `check_valid(str[end])` check with a post-loop `has_count` guard, and added `"""..."""` docstrings with 4-space indented signatures above `encode` and `decode`.

## Interactive Notebook

Launch the Pluto notebook from inside `run-length-encoding/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./run-length-encoding_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
