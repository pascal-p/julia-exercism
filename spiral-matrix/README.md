# Spiral Matrix

Given the size, return a square matrix of numbers in spiral order.

The matrix should be filled with natural numbers, starting from 1
in the top-left corner, increasing in an inward, clockwise spiral order,
like these examples:

###### Spiral matrix of size 3

```text
1 2 3
8 9 4
7 6 5
```

###### Spiral matrix of size 4

```text
 1  2  3 4
12 13 14 5
11 16 15 6
10  9  8 7
```

## Source

Reddit r/dailyprogrammer challenge #320 [Easy] Spiral Ascension. [https://www.reddit.com/r/dailyprogrammer/comments/6i60lr/20170619_challenge_320_easy_spiral_ascension/](https://www.reddit.com/r/dailyprogrammer/comments/6i60lr/20170619_challenge_320_easy_spiral_ascension/)

## Lessons learned

- **Eliminating closure boxing (`Core.Box`):** Capturing and mutating a local variable inside a nested closure (`k = 0; incr!() = k += 1`) forced Julia to heap-box `k` as `Any`, causing `spiral_matrix(100)` to allocate **231,928 bytes** for an 80,000-byte matrix. Replacing `incr!()` with inline `(k += 1)` dropped allocations to **80,088 bytes** (zero extra overhead beyond the matrix itself).
- **Unified `while u ≤ v` spiral loop:** Replacing `while true ... end_ == 0 && break` (which ran extra empty iterations after `start_ > end_` and required a separate odd-`n` center-cell branch) with `k, u, v = 0, 1, Int(n); while u ≤ v ... end` handles even and odd `n` uniformly without unsigned underflow on `v - 1`.
- **Standard validation exceptions (`ArgumentError` over `@assert`):** Replaced `@assert n ≥ 0` with `n < 0 && throw(ArgumentError(...))` so user input validation throws a standard `ArgumentError` consistently across negative and non-integer inputs.
- **Docstring placement & archiving legacy files:** Moved the docstring from above `const DT = Matrix{Int}` directly above `spiral_matrix` with a 4-space indented signature, and archived the superseded `spiral_matrix.jl` so `tools/check.jl` runs JET on `spiral-matrix.jl`.

## Interactive Notebook
Launch the Pluto notebook from inside `spiral-matrix/`:
```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./spiral-matrix_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
