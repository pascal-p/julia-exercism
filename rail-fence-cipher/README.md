# Rail Fence Cipher

Implement encoding and decoding for the rail fence cipher.

The Rail Fence cipher is a form of transposition cipher that gets its name from
the way in which it's encoded. It was already used by the ancient Greeks.

In the Rail Fence cipher, the message is written downwards on successive "rails"
of an imaginary fence, then moving up when we get to the bottom (like a zig-zag).
Finally the message is then read off in rows.

For example, using three "rails" and the message "WE ARE DISCOVERED FLEE AT ONCE",
the cipherer writes out:

```text
W . . . E . . . C . . . R . . . L . . . T . . . E
. E . R . D . S . O . E . E . F . E . A . O . C .
. . A . . . I . . . V . . . D . . . E . . . N . .
```

Then reads off:

```text
WECRLTEERDSOEEFEAOCAIVDEN
```

To decrypt a message you take the zig-zag shape and fill the ciphertext along the rows.

```text
? . . . ? . . . ? . . . ? . . . ? . . . ? . . . ?
. ? . ? . ? . ? . ? . ? . ? . ? . ? . ? . ? . ? .
. . ? . . . ? . . . ? . . . ? . . . ? . . . ? . .
```

The first row has seven spots that can be filled with "WECRLTE".

```text
W . . . E . . . C . . . R . . . L . . . T . . . E
. ? . ? . ? . ? . ? . ? . ? . ? . ? . ? . ? . ? .
. . ? . . . ? . . . ? . . . ? . . . ? . . . ? . .
```

Now the 2nd row takes "ERDSOEEFEAOC".

```text
W . . . E . . . C . . . R . . . L . . . T . . . E
. E . R . D . S . O . E . E . F . E . A . O . C .
. . ? . . . ? . . . ? . . . ? . . . ? . . . ? . .
```

Leaving "AIVDEN" for the last row.

```text
W . . . E . . . C . . . R . . . L . . . T . . . E
. E . R . D . S . O . E . E . F . E . A . O . C .
. . A . . . I . . . V . . . D . . . E . . . N . .
```

If you now read along the zig-zag shape you can read the original message.

* * * *

## Lessons learned

- **Validation order in `check_fn`:** Validate `rails ≤ 0` *before* early-returning on `isempty(msg) || rails > length(msg)` so `encode("", 0)` and `decode("", -2)` still throw `ArgumentError`.
- **UTF-8 character indexing vs. byte indexing:** `String` indexing in Julia uses UTF-8 byte offsets; converting to `chars = collect(msg)` before indexing `1..n` prevents `StringIndexError` on multi-byte characters (e.g. `decode("éabc", 2)`).
- **Generic signatures & macro hygiene (`@enc_dec_checker`):**
  - Widened `String` / `Int` parameters to `AbstractString` / `Integer` (accepting `SubString`, `Int32`, etc.) and returned `String(msg)` on early exit for a consistent return type.
  - Unwrapped `:where` / `:(::)` AST nodes so return-type annotations (`::String`, `::Bool`) are unnecessary, moved the docstring above `macro`, and returned `esc(fn)`.
- **$O(n)$ string building & deduplication:**
  - Replaced `foldl(..., init = [])` (`Vector{Any}`) + `join` in `encode` with a single typed comprehension `String([ch for row in rows for ch in row if ch != DEFL])`.
  - Replaced $O(n^2)$ `string(msg, ...)` loop concatenation in `read_rails` with `IOBuffer` + `String(take!(buf))`.
  - Unified `fill_incr` / `fill_decr` in `fill_rails` into `fillfn(ix, start_, end_; incr = 1)` and forwarded `defl` to `init_rows`.


## Source
Wikipedia [https://en.wikipedia.org/wiki/Transposition_cipher#Rail_Fence_cipher](https://en.wikipedia.org/wiki/Transposition_cipher#Rail_Fence_cipher)

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
