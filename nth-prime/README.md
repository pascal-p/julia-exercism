# Nth Prime

Given a number n, determine what the nth prime is.

By listing the first six prime numbers: 2, 3, 5, 7, 11, and 13, we can see that
the 6th prime is 13.

If your language provides methods in the standard library to deal with prime
numbers, pretend they don't exist and implement them yourself.

## Running the tests

To run the tests, run `julia runtests.jl`


## Lessons learned

- **Recursive sieve bootstrap (`isqrt(n)`):** Sieving a new segment using only primes already in `_PRIMES` silently polluted `_PRIMES` with composites (e.g., cold-start `nth_prime(100)` returned `493 = 17 × 29` instead of `541` because `17, 19, 23` were not yet in `_PRIMES`). Ensuring `s = isqrt(n); last_prime < s && gen_primes_upto!(s)` before sieving guarantees every prime `≤ √n` is present, and changing `ix > m && break` to `continue` avoids skipping larger primes when one prime has no multiple in a small window.
- **Proven Rosser–Schoenfeld upper bound:** The heuristic `ceil(Int, n * log(n) * 1.2)` undershot small `n` (e.g., `n = 10` gave `28 < 29`, causing a `BoundsError`). Using the proven bound $p_n < n(\ln n + \ln\ln n)$ for all $n \ge 6$ eliminates undershoots.
- **Input validation (`num ≤ 0` and `Bool <: Integer`):** Checking `num ≤ 0` (not just `num == 0`) prevents negative indices from throwing `BoundsError`, and dispatching `nth_prime(::Bool)` explicitly rejects booleans with `ArgumentError`.
- **Avoiding splatting (`push!(v, [...]...)`), `BitVector`, and `@view`:** Replacing `push!(_PRIMES, [last_prime + 2x for x ∈ 1:m if prime_ind[x]]...)` with a direct loop (`for ix ∈ 1:m; prime_ind[ix] && push!(_PRIMES, last_prime + 2ix); end`), switching `fill(true, ...)` to `trues(...)` (`BitVector`, 8× smaller), and iterating `@view(_PRIMES[2:end])` produced a massive speedup on `YaPrime.nth_prime(10_000_001)`:

| Metric      | Before       | After         | Improvement       |
|-------------|--------------|---------------|-------------------|
| Time        | `7.43 s`     | **`0.635 s`** | **11.7× faster**  |
| Allocations | `29,050,000` | **`21`**      | **1.38M× fewer**  |
| Memory      | `1.266 GiB`  | **`217 MiB`** | **5.8× less**     |

## Interactive Notebook
Launch the Pluto notebook from inside `nth-prime/`:
```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./nth-prime_pluto.jl")'
```

## Source

A variation on Problem 7 at Project Euler [http://projecteuler.net/problem=7](http://projecteuler.net/problem=7)


## Submitting Incomplete Solutions

It's possible to submit an incomplete solution so you can see how others have completed the exercise.
