const RESPONSES = (
    question = "Sure.",
    yelling = "Whoa, chill out!",
    silence = "Fine. Be that way!",
    misc = "Whatever.",
    forceful_question = "Calm down, I know what I'm doing!",
)

"""
    bob(stimulus::AbstractString) -> String

Return Bob's response to `stimulus` based on whether it is silence, a yelled
question, yelling, a question, or anything else.

A message counts as yelling when it contains at least one uppercase Unicode
letter and no lowercase Unicode letters; caseless scripts (e.g. CJK) and
strings containing only digits or punctuation do not trigger yelling.
"""
function bob(stimulus::AbstractString)
    s = strip(stimulus)
    isempty(s) && return RESPONSES.silence

    is_question = endswith(s, '?')
    is_yelling = any(isuppercase, s) && !any(islowercase, s)

    is_yelling && is_question && return RESPONSES.forceful_question
    is_yelling && return RESPONSES.yelling
    is_question && return RESPONSES.question
    RESPONSES.misc
end
