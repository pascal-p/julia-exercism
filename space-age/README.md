# Space Age

Given an age in seconds, calculate how old someone would be on:

   - Earth: orbital period 365.25 Earth days, or 31557600 seconds
   - Mercury: orbital period 0.2408467 Earth years
   - Venus: orbital period 0.61519726 Earth years
   - Mars: orbital period 1.8808158 Earth years
   - Jupiter: orbital period 11.862615 Earth years
   - Saturn: orbital period 29.447498 Earth years
   - Uranus: orbital period 84.016846 Earth years
   - Neptune: orbital period 164.79132 Earth years

So if you were told someone were 1,000,000,000 seconds old, you should
be able to say that they're 31.69 Earth-years old.

If you're wondering why Pluto didn't make the cut, go watch [this
youtube video](http://www.youtube.com/watch?v=Z_2gbGXzFbs).


## Running the tests

To run the tests, run `julia runtests.jl`


## Lessons learned

- **Concrete constants over abstract `Dict`s:** Replaced `Dict{String,Real}` with a `NamedTuple` (`ORBITAL_PERIODS`) and precomputed `planet_year_sec` interpolated directly into `@eval`-generated methods, eliminating runtime dictionary lookups and abstract value boxing.
- **No abstract return-type annotations & `@doc` inside `@eval`:** Dropped the `::Real` return-type annotation so `Float64` is inferred cleanly, and built `doc` strings outside `@eval` using `@doc $doc` to avoid string-interpolation scoping issues.
- **Domain & `Bool <: Real` guards:** Widened `sec::Integer` to `sec::Real` while explicitly rejecting `Bool` (`ArgumentError`) and negative durations (`DomainError`).


## Source

Partially inspired by Chapter 1 in Chris Pine's online Learn to Program tutorial. [http://pine.fm/LearnToProgram/?Chapter=01](http://pine.fm/LearnToProgram/?Chapter=01)

