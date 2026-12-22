"""
Bob is a lackadaisical teenager. In conversation, his responses are very limited.

Bob answers 'Sure.' if you ask him a question, such as "How are you?".
He answers 'Whoa, chill out!' if you YELL AT HIM (in all capitals).
He answers 'Calm down, I know what I'm doing!' if you yell a question at him.
He says 'Fine. Be that way!' if you address him without actually saying anything.
He answers 'Whatever.' to anything else.

Bob's conversational partner is a purist when it comes to written communication and always follows normal rules regarding sentence punctuation in English.
"""

# NOTE: punctuation ! ' # S % & ' ( ) * + , - . / : ; < = > ? @ [ / ] ^ _ { | } ~

const RESP = Dict{Symbol,String}(
    :question => "Sure.",
    :yelling => "Whoa, chill out!",
    :silence => "Fine. Be that way!",
    :misc => "Whatever.",
    :forceful_question => "Calm down, I know what I'm doing!",
)

function bob(stimulus::AbstractString)
    s = strip(stimulus)
    isempty(s) && return RESP[:silence]

    is_question = endswith(s, '?')
    is_yelling = any(isuppercase, s) && !any(islowercase, s)

    if is_yelling && is_question
        RESP[:forceful_question]
    elseif is_yelling
        RESP[:yelling]
    elseif is_question
        RESP[:question]
    else
        RESP[:misc]
    end
end

# match(r"\A[A-Z0-9\s!'#\$%&\(\)\*\+\,\-\./:;<=>@\[\]\\^_\{\|\}~]+\?\z]+\z", stimulus) !== nothing
# !all(l -> uppercase(l) == l, stimulus)
# !all(l -> match(r"\A[!\?'#\$%&\(\)\*\+\,\-\./:;<=>@\[\]\\^_\{\|\}~]+\z", string(l)), stimulus) &&  # not punctuation only!
# !all(l -> match(r"\A[0-9!\?'#\$%&\(\)\*\+\,\-\./:;<=>@\[\]\\^_\{\|\}~]+\z", string(l)), stimulus) # not digit nor punctuation only
