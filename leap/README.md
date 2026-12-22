# Leap

Given a year, report if it is a leap year.

The tricky thing here is that a leap year in the Gregorian calendar occurs:

```text
on every year that is evenly divisible by 4
  except every year that is evenly divisible by 100
    unless the year is also evenly divisible by 400
```

For example, 1997 is not a leap year, but 1996 is.  1900 is not a leap
year, but 2000 is.

## Notes

Though our exercise adopts some very simple rules, there is more to
learn!

For a delightful, four minute explanation of the whole leap year
phenomenon, go watch [this youtube video][video].

[video]: http://www.youtube.com/watch?v=xX96xng7sAE

## Source

JavaRanch Cattle Drive, exercise 3 [http://www.javaranch.com/leap.jsp](http://www.javaranch.com/leap.jsp)

## Lessons learned

- **Generic `Integer` dispatch & `Bool` guard:** Constrained `is_leap_year(year::Integer)` so non-integers (like `Float64`) raise `MethodError`, and added `is_leap_year(::Bool)` to reject `Bool <: Integer` with `ArgumentError`.
- **Idiomatic one-liner & short-circuit order:** Simplified to `is_leap_year(year::Integer) = iszero(year % 4) && (!iszero(year % 100) || iszero(year % 400))`, removing commented-out code, using `iszero` for type-generic zero checks, and testing the common case (`% 4`) first.
- **Exact remainder semantics across integer types:** Verified proleptic Gregorian behavior for `0` and negative years, `Int16`, `UInt`, `BigInt`, and `typemax(Int)` with zero allocations and full type stability.

## Interactive Notebook

Launch the Pluto notebook from inside `leap/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./leap_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
