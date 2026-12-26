## Two Bucket

Given two buckets of different size, demonstrate how to measure an exact number of liters by strategically transferring liters of fluid between the buckets.


## Source

Water Pouring Problem [http://demonstrations.wolfram.com/WaterPouringProblem/](http://demonstrations.wolfram.com/WaterPouringProblem/)

## Lessons learned

- **Parse error in triple-quoted string:** An unescaped `$` (`FS ≡ Fill $`) inside a docstring caused a hard `ParseError` under Julia's modern parser (`JuliaSyntax`), preventing both `JuliaFormatter` and test execution from loading the file.
- **Wrong shortcut for `goal == capacity(other)`:** Checking `pb.goal == capacity(b1) || pb.goal == capacity(b2)` and returning `(1, start, 0)` produced a wrong 1-move answer when `goal` matched the *other* bucket (e.g., `measure(2, 3, 3, :one)` returned `(1, :one, 0)` instead of `(2, :two, 2)`). Filling the starting bucket on move 1 and the other bucket on move 2 is the unique 2-move shortest path whenever `goal == dst_cap`, while `goal == src_cap` succeeds in 1 move.
- **Single-bucket goal contract & missing goal check after fill:** Allowing `content(b1) + content(b2) == goal` with `goal ≤ b1 + b2` conflicted with the Exercism Two Bucket spec (goals larger than `max(b1, b2)` are impossible) and was only hidden on cases like `measure(6, 15, 9, :one)` and `measure(5, 3, 4, :two)` because `strategy` skipped checking `goal_reached` after `filling`, while `solution` misreported `:two` for combined totals. Restricting `1 ≤ goal ≤ max(b1, b2)` and checking `src == goal || dst == goal` after every step aligns with BFS across all solvable cases.
- **Validation contracts & `Base.gcd`:** Replaced `@assert` (`AssertionError`) with explicit `ArgumentError` guards, allowed equal-capacity buckets (`b1 == b2`), rejected `Bool <: Integer`, and removed the custom `gcd` function that shadowed `Base.gcd` (and embedded a string literal inside the function body instead of a docstring).
- **Zero-allocation simulation & integer-subtype safety:** Replaced heap-allocated 1-element `Vector{Int}` mutable wrapper structs (`Bucket`, `Problem`) and `println` side effects with a pure scalar loop `_pour_steps` (0 bytes allocated). Accepting generic `Integer` inputs via `promote_type`, keeping `moves` in `promote_type(Int, T)` (preventing `Int8`/`UInt8` overflow when move counts exceed 127/255), and computing `dst_cap - dst` and `src - pour` without underflow makes `measure` safe across all signed, unsigned, and `BigInt` subtypes.
- **Style & docstrings:** Adopted `style-guide.md` conventions (`∈`, `≤`, `≠`, short-circuit guards, implicit final returns) and added a triple-quoted docstring with a 4-space indented signature above `measure`.
