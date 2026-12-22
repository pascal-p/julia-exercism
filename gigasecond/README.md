# Gigasecond

Given a moment, determine the moment that would be after a gigasecond
has passed.

A gigasecond is 10^9 (1,000,000,000) seconds.

## Source

Chapter 9 in Chris Pine's online Learn to Program tutorial. [http://pine.fm/LearnToProgram/?Chapter=09](http://pine.fm/LearnToProgram/?Chapter=09)

## Lessons learned

- **Use `Dates` arithmetic directly:** Replaced the low-level `Dates.value(date) + GIGA_SEC |> Millisecond |> Dates.UTInstant{Millisecond} |> DateTime` pipeline with `date + GIGASECOND`, keeping the code idiomatic and decoupled from `DateTime` internals.
- **Exact integer period constant:** Defined `const GIGASECOND = Second(1_000_000_000)` using an exact `Int64` literal with digit separators rather than `1e9` (`Float64`), avoiding unnecessary floating-point representation and making the unit explicit in the type.
- **Dispatch for `Date` inputs:** Added `add_gigasecond(date::Date) = add_gigasecond(DateTime(date))` so calendar dates are cleanly promoted to midnight `DateTime` without type piracy.
- **Test-set interpolation & determinism:** Replaced the `Dict` and buggy `"add gigasecond to $sample[1]"` interpolation (which printed the entire `Pair` followed by `[1]`) with a deterministic `Vector` of pairs and destructured `(input, expected) ∈ samples`.
- **Edge-case coverage:** Added tests for millisecond preservation, century and standard leap years (Feb 29), year-boundary and epoch crossings, year `0` / negative years, and exact elapsed milliseconds (`1_000_000_000_000`).

## Interactive Notebook

Launch the Pluto notebook from inside `gigasecond/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./gigasecond_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
