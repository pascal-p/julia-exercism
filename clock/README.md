# Clock

Implement a clock that handles times without dates.

You should be able to add and subtract minutes to it.

Two clocks that represent the same time should be equal to each other.

## Source

Pairing session with Erin Drummond [https://twitter.com/ebdrummond](https://twitter.com/ebdrummond)

## Lessons learned

- **Preserving seconds and fixing period subtraction:** `+(clock::Clock, min::Minute)` previously dropped `clock.sec` (returning `Clock(..., min)` with `sec = 0`), `-(clock::Clock, min::Minute, sec::Second)` completely ignored its `min` argument, and subtracting seconds used `round(Int, sec.value / 3600)` which was off by an hour across hour boundaries (e.g. `Clock(2, 0, 0) - Second(3700)` returned `"01:58:20"` instead of `"00:58:20"`). Delegating all period arithmetic through modular normalization in `Clock` fixes every case at once.
- **Exact overflow-safe modular arithmetic:** Replaced float `ceil`/`round` divisions and signed `%` carry logic (which overflowed on `Clock(typemax(Int), 60)` to produce `"-8:00"` and lost precision on large periods like `Minute(10^18 + 1)`) with exact `mod` reduction modulo `HOURS_PER_DAY` (24), `MINS_PER_DAY` (1440), and `SECS_PER_DAY` (86400) followed by `divrem`.
- **`Dates.CompoundPeriod` instead of 3-arg `+` permutations:** Because Julia evaluates `Minute(3) + Second(10)` as a `Dates.CompoundPeriod`, defining binary `+`/`-` for `Hour`, `Minute`, `Second`, and `Dates.CompoundPeriod` (via `foldl`) replaces six 3-argument `+` overloads and naturally supports arbitrary chained period expressions.
- **Idiomatic Julia & zero-allocation formatting:** Streamlined constructors to one inner normalizing constructor plus an outer `Hour`/`Minute`/`Second` forwarder, replaced `print(io, @sprintf(...))` with direct `@printf(io, ...)`, added a docstring on `Clock`, and used named constants with implicit final returns.

## Interactive Notebook

Launch the Pluto notebook from inside `clock/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./clock_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
