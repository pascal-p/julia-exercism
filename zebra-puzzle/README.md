# Zebra Puzzle

Solve the classic Zebra Puzzle:

1. There are five houses.
2. The Englishman lives in the red house.
3. The Spaniard owns the dog.
4. Coffee is drunk in the green house.
5. The Ukrainian drinks tea.
6. The green house is immediately to the right of the ivory house.
7. The Old Gold smoker owns snails.
8. Kools are smoked in the yellow house.
9. Milk is drunk in the middle house.
10. The Norwegian lives in the first house.
11. The man who smokes Chesterfields lives in the house next to the man with the fox.
12. Kools are smoked in the house next to the house where the horse is kept.
13. The Lucky Strike smoker drinks orange juice.
14. The Japanese smokes Parliaments.
15. The Norwegian lives next to the blue house.

Each of the five houses is painted in a different color, and their inhabitants are of different nationalities, own different pets, drink different beverages, and smoke different brands of cigarettes.

Who drinks water? Who owns the zebra?

## Running the tests

To run the tests, run `julia runtests.jl`.

## Source

Wikipedia [Zebra Puzzle](https://en.wikipedia.org/wiki/Zebra_Puzzle).

## Lessons learned

- **Typo causing `MethodError` on `nothing`:** The original Pluto script defined `"Chesterfield"` (singular) in the smoke list but checked `adj("Chesterfields", s, "Fox", ps)` (plural). Because `findfirst` returned `nothing`, `abs(nothing - idx)` crashed with `MethodError` before any solution could be found. Fixing the spelling and guarding `eq`, `adj`, and `right_of` against `nothing` eliminates the crash and lets `JET` verify all call paths cleanly.
- **Standalone library API instead of top-level Pluto script:** Extracted the solver out of `PlutoUI.with_terminal()` top-level code into pure, testable functions (`solve()`, `drinks_water()`, `owns_zebra()`) and added a full `runtests.jl` that verifies all 15 clues plus edge cases.
- **Positional `permutations` & empty-input base case:** The original `permutations` returned an empty vector for `Int[]` (instead of `[Int[]]`), returned `Vector{Any}` via `nl = []`, and filtered by value (`y != x`) which dropped duplicates. Switching to positional indexing with concrete `Vector{Vector{T}}` and `sizehint!` handles empty and duplicate inputs cleanly without dynamic dispatch.
- **Idiomatic Julia & docstrings:** Replaced abstract return-type annotations (`::VVT`) with concrete types (`House` named-tuple alias), widened helpers to `AbstractVector`, and used `∈` loops, Unicode `≠`, short-circuit `|| continue` guards, implicit final returns, and 4-space indented docstrings.

## Version compatibility

This exercise has been tested on Julia versions >=1.6.
