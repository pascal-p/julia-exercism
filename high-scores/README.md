# High Scores

Welcome to High Scores

## Instructions

Manage a game player's High Score list.

Your task is to build a high-score component of the classic Frogger game, one of the highest selling and addictive games of all time, and a classic of the arcade era. Your task is to write methods that return the highest score from the list, the last added score and the three highest scores.

## Lessons learned

- **Avoiding `Unsigned.(scores)` copies & supporting `BigInt`/`Int128`:** Broadcasting `Unsigned.(scores)` to reject negatives copied the entire vector on every call and crashed with `MethodError` on `BigInt` (which has no unsigned counterpart), while a narrowing `::UInt` return annotation truncated `Int128` with `InexactError`. Accepting `const TScore = AbstractVector{<:Integer}` directly and omitting abstract/narrowing return annotations preserves concrete element types (`Int`, `UInt`, `Int128`, `BigInt`, `Bool`) with zero extra allocations.
- **Dispatched validation (`check_scores`):** Splitting validation into `check_scores(::AbstractVector{<:Unsigned})` (only checking `isempty`) and `check_scores(::AbstractVector{<:Integer})` (checking `isempty` and short-circuiting `any(<(0), scores)`) avoids unnecessary negative checks on unsigned vectors at compile time.
- **Hygienic, general function-wrapping macros (`@check_scores`):** Unwrapping optional `where`, `::`, and `kw` AST nodes cleanly in a `while` loop, validating `fn.head in (:function, :(=))`, injecting `check_scores($arg)`, and returning `esc(fn)` makes `@check_scores` hygienic and resilient to arbitrary function signatures.
- **$O(n)$ top-k selection with `partialsort`:** Replacing `sort(scores, rev = true)[1:min(3, length(scores))]` ($O(n \log n)$) with `partialsort(scores, 1:min(3, length(scores)); rev = true)` computes the top 3 scores in $O(n)$ time without mutating `scores`.

## Interactive Notebook
Launch the Pluto notebook from inside `high-scores/`:
```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./high-scores_pluto.jl")'
```

## Source

### Created by

- @behrtam

### Adapted for Julia

- @Corto

### Based on

Tribute to the eighties' arcade game Frogger
