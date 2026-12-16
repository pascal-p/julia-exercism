# RNA Transcription

Given a DNA strand, return its RNA complement (per RNA transcription).

Both DNA and RNA strands are a sequence of nucleotides.

The four nucleotides found in DNA are adenine (**A**), cytosine (**C**),
guanine (**G**) and thymine (**T**).

The four nucleotides found in RNA are adenine (**A**), cytosine (**C**),
guanine (**G**) and uracil (**U**).

Given a DNA strand, its transcribed RNA strand is formed by replacing
each nucleotide with its complement:

* `G` -> `C`
* `C` -> `G`
* `T` -> `A`
* `A` -> `U`

## Lessons learned

- **Generic `AbstractString` signature:** Widening `to_rna(dna::String)` to `to_rna(dna::AbstractString)` accepts `SubString` slices (e.g., from `split`) as well as `String`.
- **Single-pass $O(n)$ string mapping with `map`:** Replacing `uppercase(dna)` (extra full-string copy) and `rna = string(rna, ...)` ($O(n^2)$ repeated concatenation) with `to_rna(dna::AbstractString) = map(transcribe, dna)` maps each `Char` directly to a concrete `String` in $O(n)$ (and handles `""` without a special guard).
- **Single-lookup `get(f, dict, key)` with `do`-block error handling:** Replacing the double check (`ch ∉ DNA_Nucleotides` followed by `MAP_DNA_RNA[ch]`) with `get(MAP_DNA_RNA, ch |> uppercase) do; throw(ErrorException(...)); end` performs one `Dict` lookup and only evaluates the error path on invalid nucleotides.
- **Proper docstring placement:** Moved the docstring from above `const DNA_Nucleotides` directly above `to_rna` with a 4-space indented signature.

## Interactive Notebook
Launch the Pluto notebook from inside `rna-transcription/`:
```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./rna-transcription_pluto.jl")'
```

## Source
Hyperphysics [http://hyperphysics.phy-astr.gsu.edu/hbase/Organic/transcription.html](http://hyperphysics.phy-astr.gsu.edu/hbase/Organic/transcription.html)

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
