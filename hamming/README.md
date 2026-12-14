# Hamming

Calculate the Hamming Distance between two DNA strands.

Your body is made up of cells that contain DNA. Those cells regularly wear out and need replacing, which they achieve by dividing into daughter cells. In fact, the average human body experiences about 10 quadrillion cell divisions in a lifetime!

When cells divide, their DNA replicates too. Sometimes during this process mistakes happen and single pieces of DNA get encoded with the incorrect information. If we compare two strands of DNA and count the differences between them we can see how many mistakes occurred. This is known as the "Hamming Distance".

We read DNA using the letters C,A,G and T. Two strands might look like this:

    GAGCCTACTAACGGGAT
    CATCGTAATGACGGCCT
    ^ ^ ^  ^ ^    ^^

They have 7 differences, and therefore the Hamming Distance is 7.

The Hamming Distance is useful for lots of things in science, not just biology, so it's a nice phrase to be familiar with :)

# Implementation notes

The Hamming distance is only defined for sequences of equal length, so
an attempt to calculate it between sequences of different lengths should
not work. The general handling of this situation (e.g., raising an
exception vs returning a special value) may differ between languages.

## Lessons learned

- **Generic `AbstractString` signatures without shared `{T}`:** Typing `distance(s₁::AbstractString, s₂::AbstractString)` (rather than `(::String, ::String)` or a constrained `(::T, ::T) where {T<:AbstractString}`) accepts `String`, `SubString` (e.g., from `split`), and mixed `(SubString, String)` pairs seamlessly, including multi-byte UTF-8 characters.
- **Zero-allocation reduction with `mapreduce` / `count`:** Replacing `reduce(+, map(tch -> tch[1] == tch[2] ? 0 : 1, zip(a, b)); init = 0)` — which allocated an intermediate `Vector{Int}` — with `mapreduce(≠, +, s₁, s₂; init = 0)` (equivalent to `count(c₁ ≠ c₂ for (c₁, c₂) ∈ zip(s₁, s₂))`) computes the distance in a single zero-allocation pass.
- **Concrete return type & personal style conventions:** Dropping the abstract `::Integer` return-type annotation preserves the concrete `Int` return type, and applying `style-guide.md` (`≠`, `s₁`/`s₂` subscripts, implicit final return, short-circuit guards, and a 4-space indented docstring signature) keeps the function concise and idiomatic.

## Interactive Notebook
Launch the Pluto notebook from inside `hamming/`:
```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./hamming_pluto.jl")'
```

## Source

The Calculating Point Mutations problem at Rosalind [http://rosalind.info/problems/hamm/](http://rosalind.info/problems/hamm/)

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
