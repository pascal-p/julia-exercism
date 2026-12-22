using Test

include("nucleotide-count.jl")

@testset "empty strand" begin
    result = count_nucleotides("")
    @test result == Dict('A' => 0, 'C' => 0, 'G' => 0, 'T' => 0)
    @test result isa Dict{Char,Int}
end

@testset "single nucleotide" begin
    @test count_nucleotides("A") == Dict('A' => 1, 'C' => 0, 'G' => 0, 'T' => 0)
    @test count_nucleotides("C") == Dict('A' => 0, 'C' => 1, 'G' => 0, 'T' => 0)
    @test count_nucleotides("G") == Dict('A' => 0, 'C' => 0, 'G' => 1, 'T' => 0)
    @test count_nucleotides("T") == Dict('A' => 0, 'C' => 0, 'G' => 0, 'T' => 1)
    @test count_nucleotides("a") == Dict('A' => 1, 'C' => 0, 'G' => 0, 'T' => 0)
end

@testset "strand with repeated nucleotide" begin
    @test count_nucleotides("GGGGGGG") == Dict('A' => 0, 'C' => 0, 'G' => 7, 'T' => 0)
end

@testset "strand with multiple nucleotides" begin
    result = count_nucleotides(
        "AGCTTTTCATTCTGACTGCAACGGGCAATATGTCTCTGTGTGGATTAAAAAAAGAGTGTCTGATAGCAGC",
    )
    @test result == Dict('A' => 20, 'C' => 12, 'G' => 17, 'T' => 21)
    @test result isa Dict{Char,Int}
end

@testset "strand with invalid nucleotides" begin
    @test_throws DomainError count_nucleotides("AGXXACT")
    for (strand, bad) ∈ [
        ("AGXXACT", 'X'),
        ("ACGU", 'U'),
        ("acgu", 'u'),
        ("AC GT", ' '),
        ("AC\nGT", '\n'),
        ("AC1GT", '1'),
        ("ACéGT", 'é'),
        ("ACαGT", 'α'),
    ]
        err = try
            count_nucleotides(strand)
            nothing
        catch e
            e
        end
        @test err isa DomainError
        @test err.val == bad
    end
end

@testset "strand with repeated nucleotides in mixed cases" begin
    @test count_nucleotides("GGGttttttgggGGaaaa") ==
          Dict('A' => 4, 'C' => 0, 'G' => 8, 'T' => 6)
end

@testset "SubString input" begin
    sub = SubString("ZZACGTacgtZZ", 3, 10)
    result = count_nucleotides(sub)
    @test result == Dict('A' => 2, 'C' => 2, 'G' => 2, 'T' => 2)
    @test result isa Dict{Char,Int}
end
