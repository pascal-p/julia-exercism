# canonical data version: 2.0.0

using Test

include("matching-brackets.jl")

@testset "Determine if a pair of brackets are correctly matched" begin
    @test matching_brackets("[]")
    @test matching_brackets("[ ]")
    @test matching_brackets("  [   ] ")
    @test !matching_brackets("[[")
    @test !matching_brackets("}{")
    @test !matching_brackets("{]")
    @test matching_brackets("{ }")
    @test matching_brackets(" (   ) ")
end

@testset "Determine if 3 or more brackets are correctly matched" begin
    @test !matching_brackets("[]]")
    @test !matching_brackets("{}[")
    @test matching_brackets("{}[]")
    @test !matching_brackets("{[])")
    @test matching_brackets("{[]}")
    @test matching_brackets("([{}({}[])])")
    @test !matching_brackets("{[)][]}")
    @test !matching_brackets("([{])")
    @test !matching_brackets("[({]})")
    @test matching_brackets("[[[ ( { ( {}, {}, {} ) } ) ]]]")
    @test !matching_brackets("[[[ ( { ( {}, {}, {} ) ) ) )))")
    @test !matching_brackets(") ) ) )))((( ( ( (")
end

@testset "Determine if expressions with non-brackets are correctly matched" begin
    @test matching_brackets("")
    @test matching_brackets("(((185 + 223.85) * 15) - 543)/2")
    @test matching_brackets(
        "\\left(\\begin{array}{cc} \\frac{1}{3} & x\\\\ \\mathrm{e}^{x} &... x^2 \\end{array}\\right)",
    )

    @test matching_brackets("sdfhgkasdhfkashkd, 9sjdh, kahsdk9shdkajhd")        # no bracket at all
    @test !matching_brackets("sdfhgkasdhfkashkd (9sjdh) kahsdk9shdkajhd) sahdkahsk")
    @test !matching_brackets("[(sdfhgkasdhfkashkd (9sjdh) kahsdk9shdkajhd)}{]")
    @test !matching_brackets("[(sdfhgkasdhfkashkd (9sjdh) kahsdk9shdkajhd)]{{}]asasas")
    @test matching_brackets("[(sdfhgkasdhfkashkd (9sjdh) kahsdk9shdkajhd)][{{}}]asasas")
end

@testset "Edge cases" begin
    # Deeply nested expressions (beyond fixed stack size 20)
    @test matching_brackets("(" ^ 25 * ")" ^ 25)
    @test matching_brackets("([{" ^ 500 * "}])" ^ 500)
    @test !matching_brackets("(" ^ 25 * ")" ^ 24)
    @test !matching_brackets("(" ^ 25 * ")" ^ 26)

    # Single unmatched brackets
    for ch ∈ ("(", "[", "{", ")", "]", "}")
        @test !matching_brackets(ch)
    end

    # Swapped and extra closing brackets
    @test !matching_brackets(")(")
    @test !matching_brackets("][")
    @test !matching_brackets("([])]")

    # SubString / AbstractString inputs
    @test matching_brackets(SubString("x([{}])y", 2, 7))
    @test !matching_brackets(SubString("x([{}])y", 2, 6))
    @test matching_brackets(SubString("abc", 2, 1))

    # Unicode text mixed with ASCII brackets
    @test matching_brackets("λ(α + [β × {γ}])")
    @test matching_brackets("🔥{✨[🎉](✓)}")
    @test !matching_brackets("λ(α + [β)]")
    @test matching_brackets("⟨not ascii brackets⟩")
end
