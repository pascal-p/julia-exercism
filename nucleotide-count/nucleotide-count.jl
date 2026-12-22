const NUCLEOTIDES = ('A', 'C', 'G', 'T')

"""
    count_nucleotides(strand::AbstractString) -> Dict{Char,Int}

Return the frequency of each DNA nucleotide (`'A'`, `'C'`, `'G'`, `'T'`) in `strand`
as a `Dict{Char,Int}`. Input is matched case-insensitively and normalized to uppercase.

Throws a `DomainError` containing the offending character if `strand` contains any
invalid nucleotide.
"""
function count_nucleotides(strand::AbstractString)
    counts = Dict{Char,Int}('A' => 0, 'C' => 0, 'G' => 0, 'T' => 0)
    for ch ∈ strand
        uc = uppercase(ch)
        uc ∈ NUCLEOTIDES ||
            throw(DomainError(ch, "invalid nucleotide; expected one of $NUCLEOTIDES"))
        counts[uc] += 1
    end
    counts
end
