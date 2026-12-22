# Nucleotide Count

Given a single stranded DNA string, compute how many times each nucleotide occurs in the string.

The genetic language of every living thing on the planet is DNA.
DNA is a large molecule that is built from an extremely long sequence of individual elements called nucleotides.
4 types exist in DNA and these differ only slightly and can be represented as the following symbols: 'A' for adenine, 'C' for cytosine, 'G' for guanine, and 'T' thymine.

Here is an analogy:
- twigs are to birds nests as
- nucleotides are to DNA as
- legos are to lego houses as
- words are to sentences as...

## Source

The Calculating DNA Nucleotides_problem at Rosalind [http://rosalind.info/problems/dna/](http://rosalind.info/problems/dna/)

## Lessons learned

- **Accurate `DomainError` payload (`err.val`):** Previously, calling `uppercase(strand)` before validation caused `DomainError(strand, ...)` to store the *uppercased full string* (mutating e.g. `"acgu"` → `"ACGU"` and `"ACéGT"` → `"ACÉGT"`). Validating per character and throwing `DomainError(ch, ...)` preserves the exact offending `Char` in `err.val`.
- **Single-pass O(n) loop & zero string allocation:** Replaced the eager `strand = uppercase(strand)` copy with `uc = uppercase(ch)` inside a single loop over `strand`, reducing allocations while preserving case-insensitive matching for `'a'`, `'c'`, `'g'`, `'t'`.
- **Generic `AbstractString` & concrete return type:** Annotated `strand::AbstractString` so `SubString` and other string views work seamlessly, and initialized `Dict{Char,Int}('A' => 0, 'C' => 0, 'G' => 0, 'T' => 0)` directly instead of via a generator comprehension.
- **Attached docstring & constant naming:** Moved `const NUCLEOTIDES = ('A', 'C', 'G', 'T')` above the docstring so `@doc count_nucleotides` attaches properly (previously detached by the `const` declaration), and adopted `∈` and short-circuit `||` guards.

## Interactive Notebook

Launch the Pluto notebook from inside `nucleotide-count/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./nucleotide-count_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.

## How to run it locally

```bash
cd ~/Projects/Julia/exercism_julia/nucleotide-count && julia ./runtests.jl
```
