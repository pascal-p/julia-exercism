# Pythagorean Triplet

A Pythagorean triplet is a set of three natural numbers, {a, b, c}, for
which,

```text
a^2 + b^2 = c^2
```

and such that,

```text
a < b < c
```

## Example
```text
3^2 + 4^2 = 9 + 16 = 25 = 5^2.
```

Given an input integer N, find all Pythagorean triplets for which `a + b + c = N`.

For example, with N = 1000, there is exactly one Pythagorean triplet for which `a + b + c = 1000`: `{200, 375, 425}`.

## Source

Problem 9 at Project Euler [http://projecteuler.net/problem=9](http://projecteuler.net/problem=9)

## Lessons learned

- **Direct divisor parameterization over brute-force Euclid loops:** Rewriting Euclid's perimeter condition `a + b + c = 2 k m (m + t) = N` as finding divisors `m ≤ isqrt(N ÷ 2)` of `N ÷ 2` and odd divisors `s = m + t` of the odd part of `(N ÷ 2) ÷ m` in `(m, 2m)` with `gcd(m, s) == 1` eliminates duplicate generation, keeps every intermediate value `≤ N` (zero overflow even for `Int8(120)`), and makes `N = 1_000_000_256` instantaneous.
- **Bug fixes in helper functions:** Fixed `to_tuple(t::Triplet)` (previously accessed `Triplet.x` on the type instead of `t.x`), removed the shadowed custom `gcd` (which checked `signbit(a) || signbit(a)` twice and threw undefined `Overflow` instead of `OverflowError`) in favor of `Base.gcd`, and replaced non-strict `lt = (t1, t2) -> t1[1] ≤ t2[1]` with strict `sort!(triples)`.
- **Concrete containers & `push!` over `vcat`:** Replaced abstract `Array{Tuple{Integer,Integer,Integer},1}` and sentinel-slice `vcat` loops (which caused `O(k²)` copying and hundreds of GiB of allocations in `ptriplets`) with concrete `NTuple{3,T}[]` / `Triplet{T}[]` and `push!`.
- **Idiomatic Julia style:** Adopted `import Base: show`, short-form one-liners, Unicode operators (`∈`, `≤`, `≠`, `÷`), `minmax`, implicit final returns, and properly placed `"""..."""` docstrings above definitions.

## Interactive Notebook

Launch the Pluto notebook from inside `pythagorean-triplet/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./pythagorean-triplet_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
