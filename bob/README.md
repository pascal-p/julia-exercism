# Bob

Bob is a lackadaisical teenager. In conversation, his responses are very limited.

Bob answers 'Sure.' if you ask him a question, such as "How are you?".

He answers 'Whoa, chill out!' if you YELL AT HIM (in all capitals).

He answers 'Calm down, I know what I'm doing!' if you yell a question at him.

He says 'Fine. Be that way!' if you address him without actually saying
anything.

He answers 'Whatever.' to anything else.

Bob's conversational partner is a purist when it comes to written communication and always follows normal rules regarding sentence punctuation in English.

## Source

Inspired by the 'Deaf Grandma' exercise in Chris Pine's Learn to Program tutorial. [http://pine.fm/LearnToProgram/?Chapter=06](http://pine.fm/LearnToProgram/?Chapter=06)

## Lessons learned

- **Replaced brittle ASCII regexes with Unicode predicates:** The original regex checks failed on `"?"`, `"¿Qué?"`, `"Is it «good»?"`, `"What about 😀?"`, and uppercase-only non-ASCII shouting such as `"ÄÖÜ!"` / `"ÄÖÜ?"`. Checking `isempty(s)`, `endswith(s, '?')`, and `any(isuppercase, s) && !any(islowercase, s)` handles full Unicode cleanly.
- **Caseless scripts vs. yelling:** Checking `isuppercase` (instead of `isletter`) ensures caseless scripts like CJK (`"你好"`, `"你好?"`) and digits/punctuation are not misclassified as yelling.
- **Zero-copy trimming & immutable lookup:** `strip(stimulus)` returns a `SubString` view without copying, and replacing `Dict{Symbol,String}` with a `const` `NamedTuple` (`RESPONSES`) eliminates dictionary hashing overhead.
- **Idiomatic control flow & docstrings:** Replaced nested `if`/`elseif` and the redundant `bob_uppercase` helper with short-circuit guards, implicit final return, and an attached `"""..."""` docstring with a 4-space indented signature.

## Interactive Notebook

Launch the Pluto notebook from inside `bob/`:

```bash
julia --project=.. -e 'using Pluto; Pluto.run(notebook="./bob_pluto.jl")'
```

## Version compatibility
This exercise has been tested on Julia versions >=1.0.

## Submitting Incomplete Solutions
It's possible to submit an incomplete solution so you can see how others have completed the exercise.
