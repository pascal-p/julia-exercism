const DNA_Nucleotides = ('A', 'C', 'G', 'T')
const RNA_Nucleotides = ('U', 'G', 'C', 'A')
const MAP_DNA_RNA =
    Dict{Char,Char}(d => r for (d, r) ∈ zip(DNA_Nucleotides, RNA_Nucleotides))

"""
    to_rna(dna::AbstractString) -> String

Return the RNA complement of DNA strand `dna` (`G→C`, `C→G`, `T→A`, `A→U`),
accepting both uppercase and lowercase nucleotides.
Throws `ErrorException` if `dna` contains any character outside `A, C, G, T`.

# Example
```jldoctest
julia> to_rna("ACGTGGTCTTAA")
"UGCACCAGAAUU"
```
"""
to_rna(dna::AbstractString) = map(transcribe, dna)

transcribe(ch::Char) = get(MAP_DNA_RNA, ch |> uppercase) do
    throw(ErrorException("$(ch) ∉ $(DNA_Nucleotides)"))
end
