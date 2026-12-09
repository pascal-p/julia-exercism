# Secret Handshake

> There are 10 types of people in the world: Those who understand
> binary, and those who don't.

You and your fellow cohort of those in the "know" when it comes to
binary decide to come up with a secret "handshake".

```text
1 = wink
10 = double blink
100 = close your eyes
1000 = jump


10000 = Reverse the order of the operations in the secret handshake.
```

Given a decimal number, convert it to the appropriate sequence of events for a secret handshake.

Here's a couple of examples:

Given the input 3, the function would return the array
["wink", "double blink"] because 3 is 11 in binary.

Given the input 19, the function would return the array
["double blink", "wink"] because 19 is 10011 in binary.
Notice that the addition of 16 (10000 in binary)
has caused the array to be reversed.

## Lessons learned
- **$O(1)$ Bitwise Decoding (`&`, `<<`) Over Repeated Subtraction:** Replacing `case_16`'s `while code ≥ 16; code -= 16` loop (which hung on `typemax(Int)` and large `BigInt`s) and `Dict`/`BASE` lookups with an immutable `NTuple{4,String}` (`ACTIONS`) and `!iszero(code & (1 << (ix - 1)))` / `!iszero(code & 16) && reverse!(actions)` runs in $O(1)$ for any `Integer`, including `typemax(Int)`, `typemax(UInt128)`, and `BigInt(2)^100 + 19`.
- **Concrete Empty Return Type (`String[]`):** Returning `String[]` instead of `[]` (`Vector{Any}`) for `code == 0` guarantees a uniform `Vector{String}` return type across all inputs.
- **Dispatching `Bool <: Integer` Explicitly:** In Julia, `Bool <: Integer`, so `secret_handshake(true)` bypassed the generic fallback `secret_handshake(t)`. Adding `secret_handshake(_::Bool) = throw(ArgumentError(...))` rejects booleans cleanly via multiple dispatch.


## Interactive Notebook
Launch the Pluto notebook from inside `secret-handshake/`:
```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./secret-handshake_pluto.jl")'
```

## Source

Bert, in Mary Poppins [http://www.imdb.com/title/tt0058331/quotes/qt0437047](http://www.imdb.com/title/tt0058331/quotes/qt0437047)

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.


