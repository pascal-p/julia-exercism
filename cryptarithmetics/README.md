## Alphametics (aka Cryptarithmetics)


### Introduction

Write a function to solve [alphametics puzzles](https://en.wikipedia.org/wiki/Alphametics).  
Alphametics is a puzzle where letters in words are replaced with numbers.

For example SEND + MORE = MONEY:

```
    S E N D
+   M O R E
------------
  M O N E Y
```

Replacing these with valid numbers gives:

```
   9 5 6 7
+  1 0 8 5
-----------
 1 0 6 5 2
```

This is correct because every letter is replaced by a different number and the words, translated into numbers, then make a valid sum.  
Each letter must represent a different digit, and the leading digit of a multi-digit number must not be zero.


### Work
Write a function to solve alphametics puzzles.

## Lessons learned

- **Missing final carry/borrow check & bogus test expectation:** Binary `check_sol(::Val{:+})` and `check_sol(::Val{:-})` never checked `pc == 0` after the digit loop, silently accepting solutions that overflowed or underflowed mod $10^k$. In `runtests.jl`, `GERALD + DONALD = ROBERT` even asserted the invalid overflow `793465 + 528465 = 1321930` (last 6 digits `321930`) instead of the unique true solution `197485 + 526485 = 723970`.
- **Single-character padding truncation & leading-zero rule:** `Eq` padded shorter operands by at most one `'_'`, causing `zip` to truncate when word lengths differed by more than 1; `yafill!` also forbade `0` for single-digit words even though only multi-digit numbers cannot have a leading zero.
- **Linear-coefficient backtracking instead of materializing $10!$ permutations:** The original solver materialized all $10! = 3{,}628{,}800$ permutations in RAM (~3 GiB), recursed per permutation (requiring `ulimit -s unlimited` to avoid `StackOverflowError`), had an off-by-one `kx < np` skipping the last permutation, and left n-ary subtraction unimplemented. Converting the equation into a linear combination $\sum c_v d_v = 0$ (supporting n-ary `+` and `-` with `Int128`/`BigInt` via a type-stable function barrier) and backtracking by descending $|c_v|$ with signed suffix-bound pruning cut the 199-word benchmark from ~59 s and 38 GiB to < 1 ms and ~200 KiB.
- **Concrete types, `AbstractString` parsing & `JET`-clean guards:** Replaced abstract `Dict{Char,Integer}` / `Vector{Integer}` fields with concrete `Int` types, widened `read_input` to `AbstractString` with flexible `r",\s*"` comma spacing, guarded `RegexMatch` captures against `nothing` for zero `JET` issues, and adopted `∈`/`∉` loops, Unicode `≤`/`≥`/`≠`, short-circuit guards, implicit final returns, and 4-space indented docstrings.
