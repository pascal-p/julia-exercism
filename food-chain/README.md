# Food Chain

Generate the lyrics of the song "I Know an Old Lady Who Swallowed a Fly."

While you could copy/paste the lyrics, or read them from a file, this problem is much more interesting if you approach it algorithmically.

This is a cumulative song of unknown origin.

This is one of many common variants:

```text
I know an old lady who swallowed a fly.
I don't know why she swallowed the fly. Perhaps she'll die.

I know an old lady who swallowed a spider.
It wriggled and jiggled and tickled inside her.
She swallowed the spider to catch the fly.
I don't know why she swallowed the fly. Perhaps she'll die.

I know an old lady who swallowed a bird.
How absurd to swallow a bird!
She swallowed the bird to catch the spider that wriggled and jiggled and tickled inside her.
She swallowed the spider to catch the fly.
I don't know why she swallowed the fly. Perhaps she'll die.

I know an old lady who swallowed a cat.
Imagine that, to swallow a cat!
She swallowed the cat to catch the bird.
She swallowed the bird to catch the spider that wriggled and jiggled and tickled inside her.
She swallowed the spider to catch the fly.
I don't know why she swallowed the fly. Perhaps she'll die.

I know an old lady who swallowed a dog.
What a hog, to swallow a dog!
She swallowed the dog to catch the cat.
She swallowed the cat to catch the bird.
She swallowed the bird to catch the spider that wriggled and jiggled and tickled inside her.
She swallowed the spider to catch the fly.
I don't know why she swallowed the fly. Perhaps she'll die.

I know an old lady who swallowed a goat.
Just opened her throat and swallowed a goat!
She swallowed the goat to catch the dog.
She swallowed the dog to catch the cat.
She swallowed the cat to catch the bird.
She swallowed the bird to catch the spider that wriggled and jiggled and tickled inside her.
She swallowed the spider to catch the fly.
I don't know why she swallowed the fly. Perhaps she'll die.

I know an old lady who swallowed a cow.
I don't know how she swallowed a cow!
She swallowed the cow to catch the goat.
She swallowed the goat to catch the dog.
She swallowed the dog to catch the cat.
She swallowed the cat to catch the bird.
She swallowed the bird to catch the spider that wriggled and jiggled and tickled inside her.
She swallowed the spider to catch the fly.
I don't know why she swallowed the fly. Perhaps she'll die.

I know an old lady who swallowed a horse.
She's dead, of course!
```

## Running the tests

To run the tests, run `julia runtests.jl`

## Source

Wikipedia [https://en.wikipedia.org/wiki/There_Was_an_Old_Lady_Who_Swallowed_a_Fly](https://en.wikipedia.org/wiki/There_Was_an_Old_Lady_Who_Swallowed_a_Fly)

## Lessons learned

- **Input validation & upper-bound checks:** Replaced `@assert 1 ≤ startv ≤ endv` (which threw `AssertionError` on invalid ranges and `BoundsError` when `endv > 8`) with explicit `ArgumentError` validation checking `1 ≤ startv ≤ endv ≤ length(VERSES)` and rejecting `Bool <: Integer` on both `recite` and `strophe`.
- **Generic integer dispatch:** Widened `startv::Int, endv::Int` to `Integer` so `Int8`, `UInt8`, `Int32`, `BigInt`, and mixed integer types work seamlessly.
- **Type-stable data & JET static analysis:** Replaced `Dict{Int, Union{String, Nothing}}` (`SPEC`) and magic-key `Dict{Int, String}` (`TEMPLATES`) with a concrete `NamedTuple` tuple `VERSES` and string interpolation, eliminating 3 `JET.report_call` static warnings (`push!(::Vector{String}, ::Nothing)`, `replace(::Nothing, ...)`, and `convert(::Type{Vector{String}}, ::AbstractArray)`) and removing runtime placeholder `replace` calls.
- **Linear-time vector construction & idioms:** Replaced $O(n^2)$ splatting (`poem = [poem..., a_strophe..., ""]`) plus `view(poem, 1:end-1)` + `::VS` copy conversion with direct in-place `_append_strophe!(poem, ix)` and inter-verse blank lines (`ix > first_v && push!(poem, "")`). Applied `style-guide.md` conventions (`∈`, `ix`, `≤`, implicit final returns, short-circuit guards) and added triple-quoted docstrings with 4-space indented signatures.

## Version compatibility

This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions

It's possible to submit an incomplete solution so you can see how others have completed the exercise.
