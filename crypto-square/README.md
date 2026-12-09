# Crypto Square

Implement the classic method for composing secret messages called a square code.

Given an English text, output the encoded version of that text.

First, the input is normalized: the spaces and punctuation are removed
from the English text and the message is downcased.

Then, the normalized characters are broken into rows.  These rows can be
regarded as forming a rectangle when printed with intervening newlines.

For example, the sentence

```text
"If man was meant to stay on the ground, god would have given us roots."
```

is normalized to:

```text
"ifmanwasmeanttostayonthegroundgodwouldhavegivenusroots"
```

The plaintext should be organized in to a rectangle.  The size of the
rectangle (`r x c`) should be decided by the length of the message,
such that `c >= r` and `c - r <= 1`, where `c` is the number of columns
and `r` is the number of rows.

Our normalized text is 54 characters long, dictating a rectangle with
`c = 8` and `r = 7`:

```text
"ifmanwas"
"meanttos"
"tayonthe"
"groundgo"
"dwouldha"
"vegivenu"
"sroots  "
```

The coded message is obtained by reading down the columns going left to
right.

The message above is coded as:

```text
"imtgdvsfearwermayoogoanouuiontnnlvtwttddesaohghnsseoau"
```

Output the encoded text in chunks that fill perfect rectangles `(r X c)`,
with `c` chunks of `r` length, separated by spaces. For phrases that are
`n` characters short of the perfect rectangle, pad each of the last `n`
chunks with a single trailing space.

```text
"imtgdvs fearwer mayoogo anouuio ntnnlvt wttddes aohghn  sseoau "
```

Notice that were we to stack these, we could visually decode the
ciphertext back in to the original message:

```text
"imtgdvs"
"fearwer"
"mayoogo"
"anouuio"
"ntnnlvt"
"wttddes"
"aohghn "
"sseoau "
```

## Lessons learned
- **Guarding Empty Input After Normalization:** Checking `length(plain_txt) == 0` *before* normalizing caused whitespace/punctuation-only inputs (`"   "`, `"...!@#"`) to crash with `BoundsError` on `chunks[end]`. Checking `n == 0` *after* `normalize_src` handles them cleanly.
- **Exact Integer Rectangle Dimensions (`isqrt`):** Using `(1.0 + √(1 + 4n)) / 2.0` overshot by `+1` on every rectangular $n = k(k + 1)$ (`2`, `6`, `12`, `56`, …). Computing `s = isqrt(n)` and checking `s * s ≥ n` / `s * (s + 1) ≥ n` is exact, branch-minimal, and free of floating-point rounding.
- **Direct Column Transposition via `IOBuffer`:** Writing normalized ASCII characters into `IOBuffer` (no regex) and emitting column `col` via `idx = col + row * c` directly into a second `IOBuffer(; sizehint = c * r + c - 1)` eliminates row-slicing off-by-one bugs (`ix + r` vs `ix + c - 1`), boxed `Vector{AbstractString}`, quadratic `foldl`, and `join`.
- **Docstring Placement & Concrete Signatures:** Placing `"""..."""` *above* `function` definitions (not inside the body) attaches them to `?cipher_text`, and omitting abstract return-type annotations keeps signatures clean and type-stable.

## Submitting Incomplete Solutions

It's possible to submit an incomplete solution so you can see how others have completed the exercise.

## Interactive Notebook
Launch the Pluto notebook from inside `crypto-square/`:
```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./crypto-square_pluto.jl")'
```

## Running the tests

To run the tests, run `julia ./runtests.jl`

## Submitting Exercises

Note that, when trying to submit an exercise, make sure the solution is in the `$EXERCISM_WORKSPACE/julia/crypto-square` directory.

You can find your Exercism workspace by running `exercism debug` and looking for the line that starts with `Workspace`.

For more detailed information about running tests, code style and linting,
please see [Running the Tests](http://exercism.io/tracks/julia/tests).

## Source

J Dalbey's Programming Practice problems [http://users.csc.calpoly.edu/~jdalbey/103/Projects/ProgrammingPractice.html](http://users.csc.calpoly.edu/~jdalbey/103/Projects/ProgrammingPractice.html)

