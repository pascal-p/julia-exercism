# Transpose

Given an input text output it transposed.

Roughly explained, the transpose of a matrix:

```text
ABC
DEF
```

is given by:

```text
AD
BE
CF
```

Rows become columns and columns become rows. See <https://en.wikipedia.org/wiki/Transpose>.

If the input has rows of different lengths, this is to be solved as follows:

- Pad to the left with spaces.
- Don't pad to the right.

Therefore, transposing this matrix:

```text
ABC
DE
```

results in:

```text
AD
BE
C
```

And transposing:

```text
AB
DEF
```

results in:

```text
AD
BE
 F
```

In general, all characters from the input should also be present in the transposed output.
That means that if a column in the input text contains only spaces on its bottom-most row(s),
the corresponding output row should contain the spaces in its right-most column(s).

## Source

Reddit r/dailyprogrammer challenge #270 [Easy]. [https://www.reddit.com/r/dailyprogrammer/comments/4msu2x/challenge_270_easy_transpose_the_input_text](https://www.reddit.com/r/dailyprogrammer/comments/4msu2x/challenge_270_easy_transpose_the_input_text)

## Lessons learned

- **Eliminating the `'\0'` sentinel & `rpad` bug:** The original implementation used `rpad(..., max_len, '\0')` and stripped `'\0'` afterward. On Julia 1.13 this throws `ArgumentError` because `'\0'` has zero `textwidth`, and any real `'\0'` in the input would be corrupted. Tracking `last_row[jx]` (the deepest input row containing column `jx`) removes sentinel characters entirely and guarantees genuine trailing spaces are preserved.
- **Correct Unicode handling (`Char` vs `textwidth` / bytes):** `rpad` aligns by display `textwidth`, which breaks on wide CJK/emoji characters (where `textwidth == 2`, `length == 1`, `ncodeunits > 1`). Converting each row via `collect(s)` and indexing `Char`s handles ASCII, Greek, CJK, and emoji uniformly.
- **Concrete types & generic input signature:** Replaced `AbstractArray` + `split(input[1], "")` (which returned `Vector{SubString{String}}` for single-line inputs and `Vector{Any}` for empty inputs) with `transpose_strings(input::AbstractVector{<:AbstractString})` returning concrete `Vector{String}` across all paths (including `String[]` and `[""]`), while accepting `SubString` inputs from `split`.
- **Single-pass `IOBuffer` construction:** Removed the slow `alt1`/`alt2`/`alt3` variants and repeated string concatenation (`string(c₁, c₂)`), replacing them with a single `IOBuffer` reused across columns via `String(take!(buf))`.
- **Idiomatic Julia style:** Adopted `∈`, `≤`, `pairs`, `eachindex`, `ix`/`jx` indices, short-circuit guards, implicit final return, and a docstring with a 4-space indented signature.

## Interactive Notebook

Launch the Pluto notebook from inside `transpose/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./transpose_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
