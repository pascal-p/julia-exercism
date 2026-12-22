# Grains

Calculate the number of grains of wheat on a chessboard given that the number
on each square doubles.

There once was a wise servant who saved the life of a prince. The king
promised to pay whatever the servant could dream up. Knowing that the
king loved chess, the servant told the king he would like to have grains
of wheat. One grain on the first square of a chess board, with the number
of grains doubling on each successive square.

There are 64 squares on a chessboard (where square 1 has one grain, square 2 has two grains, and so on).

Write code that shows:
- how many grains were on a given square, and
- the total number of grains on the chessboard

## For bonus points

Did you get the tests passing and the code clean? If you want to, these
are some additional things you could try:

- Optimize for speed.
- Optimize for readability.

Then please share your thoughts in a comment on the submission. Did this
experiment make the code better? Worse? Did you learn anything from it?

## Source

JavaRanch Cattle Drive, exercise 6 [http://www.javaranch.com/grains.jsp](http://www.javaranch.com/grains.jsp)

## Lessons learned

- **Eliminated brittle macros & fixed narrow-integer / `BigInt` bugs:** Replaced the unhygienic `@check_int_arg` / `@check_uint_arg` macros with a single `_check_square(square::Integer)` guard helper that validates `1 ≤ square ≤ 64` and returns `Int(square)`. This fixed silent overflow for narrow types (`Int8`–`UInt32` returned `0x00` / `0xff` for square 64) and `MethodError` on `Unsigned(::BigInt)`.
- **Exact overflow-free bitshifts (`UInt64`):** Replaced `UT(2)^square - one(UT)` (which only passed at `square = 64` via double wrap-around overflow in `UInt64`) with `UInt64(1) << (_check_square(square) - 1)` for `on_square` and `typemax(UInt64) >> (LIM - _check_square(square))` for `total_after` — branch-free, type-stable, zero-allocation, and exact through square 64 (`2^64 - 1 = 18_446_744_073_709_551_615`).
- **Idiomatic error handling & `Bool` guard:** Updated `DomainError` to pass the offending value (`DomainError(square, ...)` so `err.val == square`) and added `::Bool` dispatch rejecting `true`/`false` (`Bool <: Integer`) with `ArgumentError`.
- **Clean docstrings & one-liners:** Simplified both `on_square` and `total_after` to one-liner short-form functions with triple-quoted docstrings and 4-space indented signatures.

## Interactive Notebook

Launch the Pluto notebook from inside `grains/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./grains_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
