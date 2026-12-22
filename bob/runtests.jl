using Test

include("bob.jl")

questions = (
    "Does this cryogenic chamber make me look fat?",
    "Hä?",
    "You are, what, like 15?",
    "fffbbcbeab?",
    "4?",
    ":) ?",
    "?",
    "Wait! Hang on. Are you going to be OK?",
    "Okay if like my  spacebar  quite a bit?   ",
    "Okay? \u00a0\t",
    "Oida?",
    "¿Qué?",
    "Café?",
    "Is it «good»?",
    "What about 😀?",
    "你好?",
    "!@#?",
)

yells = (
    "WATCH OUT!",
    "FCECDFCAAB",
    "FCÄEÜCÖDFCẞAB",
    "ÄÖÜ!",
    "1, 2, 3 ÄÖÜ!",
    "ΨΩ!",
    "A",
    "1, 2, 3 GO!",
    "ZOMG THE %^*@#\$(*^ ZOMBIES ARE COMING!!11!!1!",
    "I HATE YOU",
    "I HATE THE DENTIST",
    "OIDA!",
)

silences = ("", "          ", "\t\t\t\t\t\t\t\t\t\t", "\n\r \t", "\u00a0\u2003\v\f")

miscs = (
    "Tom-ay-to, tom-aaaah-to.",
    "Let's go make out behind the gym!",
    "It's OK if you don't want to work for the NSA.",
    "Es ist okay, wenn du nicht für den BND arbeiten möchtest.",
    "1, 2, 3",
    "!@#\$%^&*()",
    "你好",
    "StrAßE",
    "Ending with ? means a question.",
    "\nDoes this cryogenic chamber make me look fat?\nno",
    "         hmmmmmmm...",
    "This is a statement ending with whitespace      ",
    "Oida.",
)

forceful_questions = (
    "WHAT THE HELL WERE YOU THINKING?",
    "WAS ZUR HÖLLE GEHT HIER VOR?",
    "OIDA?",
    "ÄÖÜ?",
    "1, 2, 3 ÄÖÜ?",
    "WHAT? \t\n",
    "A?",
)

response = Dict(
    :question => "Sure.",
    :yelling => "Whoa, chill out!",
    :silence => "Fine. Be that way!",
    :misc => "Whatever.",
    :forceful_question => "Calm down, I know what I'm doing!",
)

@testset "questions" begin
    @testset "$question" for question in questions
        @test bob(question) == response[:question]
    end
end

@testset "yelling" begin
    @testset "$yell" for yell in yells
        @test bob(yell) == response[:yelling]
    end
end

@testset "silence" begin
    @testset "$silence" for silence in silences
        @test bob(silence) == response[:silence]
    end
end

@testset "misc" begin
    @testset "$misc" for misc in miscs
        @test bob(misc) == response[:misc]
    end
end

@testset "forceful questions" begin
    @testset "$question" for question in forceful_questions
        @test bob(question) == response[:forceful_question]
    end
end

@testset "AbstractString / SubString inputs" begin
    @test bob(SubString("WATCH OUT!", 1, 10)) == response[:yelling]
    @test bob(SubString("How are you?  ", 1, 12)) == response[:question]
    @test bob(SubString("   \t  ", 1, 4)) == response[:silence]
    @test bob(SubString("HEY? ", 1, 5)) == response[:forceful_question]
    @test bob(SubString("Whatever.", 1, 9)) == response[:misc]
end
