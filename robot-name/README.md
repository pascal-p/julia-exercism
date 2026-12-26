# Robot Name

Manage robot factory settings.

When a robot comes off the factory floor, it has no name.

The first time you turn on a robot, a random name is generated in the format
of two uppercase letters followed by three digits, such as RX837 or BC811.

Every once in a while we need to reset a robot to its factory settings,
which means that its name gets wiped. The next time you ask, that robot will
respond with a new random name.

The names must be random: they should not follow a predictable sequence.
Using random names means a risk of collisions. Your solution must ensure that
every existing robot has a unique name.

The test suite only generates ~100 names by default.
There are ~700k valid names, so it will only give a small chance of collisions.
Consider testing your solution for collisions in some other way in addition to the test suite.

This exercise continues our exploration of Julia's
[type system](https://docs.julialang.org/en/v1/manual/types/),
this time with mutable types,
and introduces us to
[random number generation](https://docs.julialang.org/en/v1/stdlib/Random/).

We will imagine that resetting the robot to the factory settings is like a surgery: it makes changes to the subject, but doesn't replace it.
We could also have modeled the problem such that resetting a robot creates a new robot, but not every problem can be modeled solely with immutable data structures (even purely functional languages deal with mutability inside their runtimes!).

In Julia, functions that mutate their arguments have a suffix `!` by convention.
So our method for doing this will be called `reset!`.

This is only a convention, but almost all published Julia code follows it and you might come to agree that it's quite helpful!

## Hints

You will need to define
a method for generating unique names,
a structure to describe robots,
a method for resetting a robot,
and a method for getting the name of a robot.

You might find it helpful to design your program first to just emit a random name for a robot (without worrying about collisions) and then later to think about and design a scheme that will avoid ever issuing duplicate names.
In your design, be thoughtful about how the run time of name generation changes as names run out. What guarantees do you want to offer the caller?

## Source

A debugging session with Paul Blackwell at gSchool.

## Lessons learned

- **Sparse Fisher-Yates pool over bounded retry loops:** Replacing the `RETRIES = 7` collision-retry loop against a non-`const` global `History` set with a `const NAME_POOL = NamePool()` backed by a sparse Fisher-Yates shuffle over `0:675_999` guarantees O(1) collision-free uniform draws all the way to full exhaustion of all 676,000 names — even if the RNG is repeatedly reseeded identically.
- **Avoid per-call RNG allocation and `abs(typemin(Int))`:** Constructing `MersenneTwister(seed)` on every call allocated ~38 KiB per name (~3.89 GiB for 100,000 names), and `abs(rand(Int))` could produce negative `typemin(Int)`. Drawing directly from the task-local RNG and encoding IDs into a 5-byte `Vector{UInt8}` transferred via `String(buf)` cut the 50,000-robot test suite from **3.26 s / 3.89 GiB → 1.1 s / 302 MiB** (mostly test-harness overhead).
- **Lazy factory-floor naming:** Initializing `Robot()` with `""` and having `reset!(r)` clear `r.name = ""` (and return `r`) matches the spec ("comes off the factory floor with no name"; "reset wipes its name") without wasting pool IDs on unused or consecutively reset robots.
- **Idiomatic Julia style:** Used `const` globals, `divrem` integer base conversion, short-circuit guards, Unicode `≠`/`≤`/`∈`, implicit final returns, and docstrings above type and function definitions.

## Interactive Notebook

Launch the Pluto notebook from inside `robot-name/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./robot-name_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
