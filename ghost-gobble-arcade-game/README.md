# Ghost Gobble Arcade Game

## Instructions

In this exercise, you need to implement some rules from [Pac-Man][Pac-Man], the classic 1980s-era arcade-game.

You have four rules to implement, all related to the game states.

> _Do not worry about how the arguments are derived, just focus on combining the arguments to return the intended result._

## 1. Define if Pac-Man eats a ghost

Define the `eat_ghost()` function that takes two parameters (_if Pac-Man has a power pellet active_ and _if Pac-Man is touching a ghost_) and returns a Boolean value if Pac-Man is able to eat the ghost.
 The function should return `True` only if Pac-Man has a power pellet active and is touching a ghost.

```julia-repl
julia> eat_ghost(false, true)
false
```

## 2. Define if Pac-Man scores

Define the `score()` function that takes two parameters (_if Pac-Man is touching a power pellet_ and _if Pac-Man is touching a dot_) and returns a Boolean value if Pac-Man scored.
 The function should return `true` if Pac-Man is touching a power pellet or a dot.

```julia-repl
julia> score(true, true)
true
```

## 3. Define if Pac-Man loses

Define the `lose()` function that takes two parameters (_if Pac-Man has a power pellet active_ and _if Pac-Man is touching a ghost_) and returns a Boolean value if Pac-Man loses.
 The function should return `true` if Pac-Man is touching a ghost and does not have a power pellet active.

```julia-repl
julia> lose(false, true)
true
```

## 4. Define if Pac-Man wins

Define the `win()` function that takes three parameters (_if Pac-Man has eaten all of the dots_, _if Pac-Man has a power pellet active_, and _if Pac-Man is touching a ghost_) and returns a Boolean value if Pac-Man wins.
 The function should return `true` if Pac-Man has eaten all of the dots and has not lost based on the parameters defined in part 3.

```julia-repl
julia>win(false, true, false)
false
```

[Pac-Man]: https://en.wikipedia.org/wiki/Pac-Man

## Lessons learned

- **Complete truth-table coverage & duplicate test fix:** `Task 3` previously duplicated `lose(true, false)` and omitted `lose(false, false)`, while `Task 4` only checked 4 of the 8 combinations for `win`. Expanded `runtests.jl` to cover every row of all four truth tables.
- **Strict `Bool` dispatch verified:** Keeping `::Bool` parameter annotations ensures non-boolean values (`Int`, `Nothing`, `String`) fail loudly with `MethodError` rather than silently coercing, and this is now tested directly.
- **Short-form definitions & docstrings:** Converted `win` to short-form one-liner syntax, removed redundant `::Bool` return-type annotations, normalized docstring signatures to 4-space indentation with `julia-repl` code fences, and added concise behavior summaries.

## Source

### Created by

- @neenjaw

### Contributed to by

- @cmccandless
- @bethanyg

### Julia version

- @corto
