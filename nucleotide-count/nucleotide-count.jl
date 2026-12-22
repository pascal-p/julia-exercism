"""
  count_nucleotides(strand)

The frequency of each nucleotide within `strand` as a dictionary.

Invalid strands raise a `DomainError`.
"""

const Nucleotides = ('A', 'C', 'G', 'T')

function count_nucleotides(strand)
    hsh = Dict(l => 0 for l in Nucleotides)

    for ch in strand
        uc = uppercase(ch)
        uc ∉ Nucleotides && throw(DomainError(ch, "all letters must be in $(Nucleotides)"))
        hsh[uc] += 1
    end

    return hsh
end
