# Queen Attack

Given the position of two queens on a chess board, indicate whether or not they
are positioned so that they can attack each other.

In the game of chess, a queen can attack pieces which are on the same row, column, or diagonal.

A chessboard can be represented by an 8 by 8 array.

So if you are told the white queen is at (2, 3) and the black queen at (5, 6), then you know you have the following set-up:

```text
_ _ _ _ _ _ _ _
_ _ _ _ _ _ _ _
_ _ _ W _ _ _ _
_ _ _ _ _ _ _ _
_ _ _ _ _ _ _ _
_ _ _ _ _ _ B _
_ _ _ _ _ _ _ _
_ _ _ _ _ _ _ _
```

You are also be able to answer whether the queens can attack each other.
In this case, that answer would be yes, they can, because both pieces share a diagonal.

## Running the tests

To run the tests, run `julia runtests.jl`


## Source

J Dalbey's Programming Practice problems [http://users.csc.calpoly.edu/~jdalbey/103/Projects/ProgrammingPractice.html](http://users.csc.calpoly.edu/~jdalbey/103/Projects/ProgrammingPractice.html)

## Lessons learned

- **Unsigned wrapping & redundant diagonal state:** Storing precomputed diagonal coefficients `(-one(T), row + col)` and `(one(T), row - col)` caused unsigned types such as `UInt8` to store `0xff` in place of `-1`, breaking cross-type `can_attack` checks against signed integers (e.g., `Queen(UInt8(...))` vs. `Queen(Int32(...))` / `Queen(Int64(...))`). Removing `_d_up`/`_d_down` and checking diagonals with addition only (`q._r + q._c == oq._r + oq._c || q._r + oq._c == oq._r + q._c`) eliminates underflow, overflow, and 4 redundant struct fields while remaining zero-allocation across all `Integer` subtypes.
- **Outer constructor & generic dispatch:** Added an outer `Queen(row::Integer, col::Integer)` constructor using `promote_type` for mixed integer types, constrained `struct Queen{T<:Integer}`, and relaxed `get_pos`, `same_col`, `same_row`, `same_diag`, and `can_attack` from shared `{T}` to `Queen` so mixed-type queens interoperate.
- **`Bool <: Integer` & boundary checks:** `check_coord` previously converted `T(BOARD_DIM)`, which threw `InexactError: Bool(8)` for `Queen{Bool}`. Comparing `1 ≤ x ≤ BOARD_DIM` directly and explicitly rejecting `Bool` with `ArgumentError` (in both `check_coord` and the outer constructor before promotion) fixes the exception contract and handles all `Integer` subtypes.
- **Style & docstrings:** Adopted `style-guide.md` conventions (`∈` in loops, `≤`, one-liner `same_diag`, implicit final returns, short-circuit guards) and added triple-quoted docstrings with 4-space indented signatures above `Queen`, `get_pos`, `same_col`, `same_row`, `same_diag`, `can_attack`, and `check_coord`.

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
