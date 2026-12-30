# Diffie Hellman

Diffie-Hellman key exchange.

Alice and Bob use Diffie-Hellman key exchange to share secrets.  They
start with prime numbers, pick private keys, generate and share public
keys, and then generate a shared secret key.

## Step 0

The test program supplies prime numbers p and g.

## Step 1

Alice picks a private key, a, greater than 1 and less than p.  Bob does
the same to pick a private key b.

## Step 2

Alice calculates a public key A.

    A =  gᵃ ≡ p

Using the same p and g, Bob similarly calculates a public key B from his
private key b.

## Step 3

Alice and Bob exchange public keys.  Alice calculates secret key s.

    s =  bᵃ ≡ p

Bob calculates

    s =  Aᵇ ≡ p

The calculations produce the same result!  Alice and Bob now share secret s.

## Source

Wikipedia, 1024 bit key from www.cryptopp.com/wiki. [http://en.wikipedia.org/wiki/Diffie%E2%80%93Hellman_key_exchange](http://en.wikipedia.org/wiki/Diffie%E2%80%93Hellman_key_exchange)

## Lessons learned

- **Use `Base.powermod` instead of `BigInt(g)^privkey % p`:** Computing the full unreduced power overflows memory and stalls on large exponents; `powermod` performs modular exponentiation in `O(log privkey)` time and constant space.
- **Fixed primality check bug (`cp ≤ isqrt(p)`):** `YA_PRIMES.isprime` used `cp < floor(√p)`, falsely accepting composite squares such as `25` and `121` as prime. Replaced it with a local exact-integer `_is_prime` helper using `isqrt` and `≤`, removing the relative `LOAD_PATH` dependency on `../primes/src`.
- **Tightened domain validation & key range:** `check_factor` now rejects `p ≤ 2` (matching its error message `"p must be a prime > 2"`), `private_key` draws from `T(2):(p - one(T))` so `1 < a < p` works for `p = 3` (`private_key(3) == 2`), and `check_key` rejects `p ≤ 2`, even `p`, `pkey < 1`, and `pkey ≥ p`.
- **Concrete return types & docstrings:** Removed abstract `::Integer` return-type annotations, dropped the redundant `using Random` import, used Unicode `≤`/`≥`, implicit final returns, short-circuit guards, and 4-space indented docstrings.

