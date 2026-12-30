
## Project Euler: Problem 35: Circular primes

The number, 197, is called a circular prime because all rotations of the digits: 197, 971, and 719, are themselves prime.  
There are thirteen such primes below 100:  
`2, 3, 5, 7, 11, 13, 17, 31, 37, 71, 73, 79, and 97`.  

How many circular primes are there below n, whereas 100 ≤ n ≤ 1_000_000?  

Note:
  - Circular primes individual rotation can exceed n.


## Tests

    circular_primes(100) should return a number.
    circular_primes(100) should return 13.
    circular_primes(100000) should return 43.
    circular_primes(250000) should return 45.
    circular_primes(500000) should return 49.
    circular_primes(750000) should return 49.
    circular_primes(1000000) should return 55.

## Lessons learned

- **O(1) boolean sieve lookup instead of O(N) `findfirst`:** The original `is_prime` performed a linear `findfirst(x -> x == n, s.cp)` scan for every rotation of every prime, taking ~58 seconds for `n = 1_000_000`. Using direct boolean indexing in `_sieve_flags` (and `searchsortedfirst` inside `Sieve`'s `is_prime`) cut total test runtime from ~119s to ~0.1s.
- **Exact `ndigits(p)` instead of `floor(Int, log(p)/log(10)) + 1`:** Floating-point logarithm inaccuracy produced `3` instead of `4` for `1000` (causing `rotation(1000)` to drop `1` and return `[1000, 10, 100]`), and threw `InexactError`/`DomainError` for `n ≤ 0`. Using `Base.ndigits(p)` avoids float rounding and shadowing `Base.ndigits`.
- **Correct sieve upper bound for rotations:** The old bound `ne = max(4n, rotation(n)...)` missed valid circular primes whose rotations exceeded `4n` (e.g. `197 → 971` and `199 → 991` for `n = 200`), undercounting `circular_prime(200)` (`15` vs `17`) and `circular_prime(2000)` (`25` vs `27`). Computing `limit = max(n, 10^ndigits(max_p) - 1)` covers every possible rotation.
- **Fixed `Sieve` undefined variable & concrete `rotation` return type:** Fixed `UndefVarError: nflag not defined` when `length(flag) ≥ length(cp)` by copying `flag`, guarded `eratosthenes!` for small `cp`, and changed `rotation` from returning `Vector{Integer}` to concrete `Vector{T}`.
- **Digit pre-filter & consolidated tests:** Multi-digit circular primes can only contain digits in `{1, 3, 7, 9}`, skipping impossible candidates before rotating. Consolidated `runtests_gen_prime.jl` into `runtests.jl` (verified against trial division) and archived the superseded file.
- **Idiomatic Julia & docstrings:** Used `∈` loops, `eachindex`, Unicode `≤`, implicit final returns, short-circuit guards, and 4-space indented docstrings.
