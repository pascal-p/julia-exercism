# Matching Brackets

Given a string containing brackets `[]`, braces `{}`, parentheses `()`,
or any combination thereof, verify that any and all pairs are matched
and nested correctly.

## Source

Ginna Baker

## Lessons learned

- **Unbounded `Vector{Char}` instead of fixed-size closure stack:** The original `stack_maker(STACK_LEN)` capped nesting depth at 20 and threw `BoundsError` on deeper expressions such as `"(" ^ 25 * ")" ^ 25`. Using Julia's built-in `Char[]` with `push!`, `pop!`, and `isempty` handles arbitrary nesting depth cleanly without custom closure machinery.
- **Generic `AbstractString` dispatch:** Widened `expr::String` to `expr::AbstractString` so `SubString` and other string types work out of the box.
- **Push expected closing delimiter:** Pushing the expected closer (`')'`, `']'`, `'}'`) on each opener removes `BRACKETS`, `OPENING_BRACKETS`, `CLOSING_BRACKETS`, and `HSHMAP` entirely — replacing repeated array scans and `Dict` lookups per character with direct `Char` comparisons and a short-circuit guard `(isempty(stack) || pop!(stack) ≠ ch) && return false`.
- **Idiomatic Julia & docstrings:** Used `∈` iteration, Unicode `≠`, implicit final return, and a standard 4-space indented docstring signature.

## Interactive Notebook

Launch the Pluto notebook from inside `matching-brackets/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./matching-brackets_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
